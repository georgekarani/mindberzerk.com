package com.mindberzerk.gvpn.tor

import android.app.ActivityManager
import android.content.Context
import android.net.LocalSocket
import android.net.LocalSocketAddress
import android.os.Process
import net.freehaven.tor.control.TorControlConnection
import org.torproject.jni.TorService
import java.io.File
import java.io.IOException

/**
 * G VPN's own connection to tor's control socket.
 *
 * tor runs in a separate process (":tor", see the manifest), so the
 * in-process TorService object is out of reach; this talks to the same
 * Unix socket TorService opens, from G VPN's main process. tor runs with
 * CookieAuthentication 0 on a socket only this app's UID can open, so an
 * empty AUTHENTICATE is enough.
 */
internal class TorControl private constructor(
    private val socket: LocalSocket,
    private val connection: TorControlConnection,
) {
    /** GETINFO [key], or null when tor cannot answer (yet). */
    fun getInfo(key: String): String? =
        try {
            connection.getInfo(key)
        } catch (_: IOException) {
            null
        }

    /** tor's SOCKS port, once its listener is open; 0 before that. */
    fun socksPort(): Int = port("net/listeners/socks")

    /**
     * tor's HTTP CONNECT proxy port (TorService opens one), 0 when none.
     * tor isolates listeners: streams here take their own circuits.
     */
    fun httpTunnelPort(): Int = port("net/listeners/httptunnel")

    /** A GETINFO net/listeners key answers "127.0.0.1:9050" (quoted); 0 when absent. */
    private fun port(key: String): Int =
        getInfo(key)
            ?.substringAfterLast(':')
            ?.trim('"', ' ', '\n')
            ?.toIntOrNull() ?: 0

    @Throws(IOException::class)
    fun signal(name: String) = connection.signal(name)

    @Throws(IOException::class)
    fun setConf(settings: List<String>) = connection.setConf(settings)

    /** RESETCONF: back to tor's defaults. (jtorctl's setConf throws on a bare key.) */
    @Throws(IOException::class)
    fun resetConf(keys: List<String>) = connection.resetConf(keys)

    fun close() {
        runCatching { socket.shutdownInput() }
        runCatching { socket.close() }
    }

    companion object {
        /** Process name tor runs in; must match android:process in the manifest. */
        private const val PROCESS_SUFFIX = ":tor"

        /** Where TorService's tor opens its control socket. */
        fun socketFile(ctx: Context): File =
            File(File(ctx.getDir(TorService::class.java.simpleName, Context.MODE_PRIVATE), "data"), "ControlSocket")

        /**
         * Removes a socket file a killed tor left behind, so the next tor
         * can create it (and so [connect] never reaches a dead one).
         */
        fun clearStaleSocket(ctx: Context) {
            socketFile(ctx).delete()
        }

        /**
         * Waits up to [timeoutMs] for tor's control socket, then connects.
         * Null when tor never opened it (tor failed to start).
         */
        fun connect(ctx: Context, timeoutMs: Long, isCancelled: () -> Boolean): TorControl? {
            val file = socketFile(ctx)
            val deadline = System.currentTimeMillis() + timeoutMs
            while (System.currentTimeMillis() < deadline && !isCancelled()) {
                if (file.exists()) {
                    val socket = LocalSocket()
                    try {
                        socket.connect(LocalSocketAddress(file.absolutePath, LocalSocketAddress.Namespace.FILESYSTEM))
                        val connection = TorControlConnection(socket.inputStream, socket.outputStream)
                        connection.launchThread(true)
                        connection.authenticate(ByteArray(0))
                        return TorControl(socket, connection)
                    } catch (_: IOException) {
                        // Created but not listening yet: try again shortly.
                        runCatching { socket.close() }
                    }
                }
                Thread.sleep(200)
            }
            return null
        }

        /**
         * Ends tor's process outright. tor-android cannot shut tor down twice
         * in one process (the second exit aborts on a destroyed mutex), so
         * every Onion session gets a fresh process and none ever exits tor
         * the slow way. Same UID, so this is allowed.
         */
        fun killTorProcess(ctx: Context) {
            val am = ctx.getSystemService(ActivityManager::class.java) ?: return
            val name = ctx.packageName + PROCESS_SUFFIX
            am.runningAppProcesses
                ?.filter { it.processName == name }
                ?.forEach { Process.killProcess(it.pid) }
        }
    }
}
