package com.mindberzerk.gvpn.tor

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.mindberzerk.gvpn.TunnelEngine
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Onion mode: the phone's traffic through the Tor network.
 *
 * Three parts:
 * - tor itself (tor-android's TorService), in its own ":tor" process,
 *   listening on a local SOCKS port and reached over its control socket
 *   ([TorControl]);
 * - hev-socks5-tunnel ([TProxy]), which turns every TCP connection on the
 *   VPN interface into a SOCKS5 connection to that port, and answers DNS
 *   with mapped addresses so names are resolved by the exit relay, never
 *   by the local network;
 * - [TorVpnService], in G VPN's main process, which owns the VPN interface
 *   and ties the two together. Bridges ([Bridges]) run here too.
 *
 * Tor carries TCP only. Other UDP is dropped, so apps using QUIC fall back
 * to TCP on their own.
 */
object TorEngine : TunnelEngine {
    data class Options(
        /** ISO 3166 country for the exit relay, lower case, or null for any. */
        val exitCountry: String?,
        /** Apps that skip the tunnel (the user's app rules). */
        val excludedApps: List<String>,
        /** "auto", "custom", or a [BridgeStage.id] to force one stage. */
        val bridgeMode: String = TorVpnService.MODE_AUTO,
        /** Bridge lines for "custom" mode (obfs4, webtunnel, snowflake or plain). */
        val customBridges: List<String> = emptyList(),
    )

    enum class Phase { OFF, STARTING, ON }

    @Volatile
    var phase = Phase.OFF
        internal set

    /** Tor's own bootstrap progress, 0 to 100. */
    @Volatile
    var bootstrapPercent = 0
        internal set

    /** The stage tor is using: "direct", "snowflake", "obfs4", "meek" or "custom". */
    @Volatile
    var bridge: String? = null
        internal set

    /** Country codes of the current circuit, guard first, exit last. */
    @Volatile
    var circuit: List<String> = emptyList()
        internal set

    /** Address of the current circuit's exit relay; null until one is known. */
    @Volatile
    var exitIp: String? = null
        internal set

    /** tor's HTTP CONNECT proxy port while Onion mode runs, 0 otherwise. */
    @Volatile
    var httpTunnelPort = 0
        internal set

    /** Why the last start failed, in tor's or Android's words; null after a clean start. */
    @Volatile
    var lastError: String? = null
        internal set

    /** The running service, while there is one. Same process, so a direct reference is safe. */
    @Volatile
    internal var service: TorVpnService? = null

    private val main = Handler(Looper.getMainLooper())

    /** Starts Onion mode. The caller must already hold VPN consent. */
    fun connect(ctx: Context, options: Options) {
        phase = Phase.STARTING
        bootstrapPercent = 0
        circuit = emptyList()
        lastError = null
        try {
            ctx.startService(TorVpnService.connectIntent(ctx, options))
        } catch (e: IllegalStateException) {
            // A background start Android refused: nothing is running.
            phase = Phase.OFF
            lastError = "background_start"
            throw e
        }
    }

    /**
     * Blocking: waits until tor has built its first circuit, or fails.
     * Returns normally when connected; throws [TorStartException] otherwise.
     */
    fun awaitConnected(timeoutMs: Long) {
        val deadline = System.currentTimeMillis() + timeoutMs
        Thread.sleep(300)
        while (true) {
            when {
                phase == Phase.ON -> return
                phase == Phase.OFF -> throw TorStartException(lastError ?: "stopped")
                System.currentTimeMillis() > deadline -> throw TorStartException("timeout")
            }
            Thread.sleep(250)
        }
    }

    /** Asks tor for fresh circuits: new exit, new IP. False when tor is not running. */
    fun newIdentity(): Boolean = service?.newIdentity() ?: false

    override fun isActive(ctx: Context) = phase != Phase.OFF

    override fun isConnected(ctx: Context) = phase == Phase.ON

    override fun traffic(ctx: Context): Pair<Long, Long>? {
        if (phase != Phase.ON) return null
        val s = runCatching { TProxy.TProxyGetStats() }.getOrNull() ?: return null
        if (s.size < 4) return null
        // Counted at the VPN interface: what it wrote to the phone's apps
        // (tx) is the download, what it read from them (rx) is the upload.
        return s[1] to s[3]
    }

    override fun stop(ctx: Context, force: Boolean) {
        val running = service ?: run {
            phase = Phase.OFF
            return
        }
        val done = CountDownLatch(1)
        main.post {
            running.shutdown()
            done.countDown()
        }
        done.await(8, TimeUnit.SECONDS)
    }
}

/** Onion mode did not come up. [reason] is "timeout", "no_consent" or tor's own words. */
class TorStartException(val reason: String) : Exception(reason)
