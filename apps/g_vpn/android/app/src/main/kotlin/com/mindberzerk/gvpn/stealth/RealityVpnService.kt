package com.mindberzerk.gvpn.stealth

import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.util.Log
import com.mindberzerk.gvpn.GvpnFamily
import com.mindberzerk.gvpn.tor.TProxy
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.InetSocketAddress
import java.net.Proxy
import java.net.ServerSocket
import java.net.Socket
import java.net.URL
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * The VPN interface for Stealth over VLESS + Reality. See [RealityEngine].
 *
 * [ACTION_CONNECT] writes Xray's config, starts Xray with a local SOCKS
 * port, checks that a request gets through, then raises the interface and
 * starts hev-socks5-tunnel. G VPN's own package is excluded from the
 * interface: Xray runs as this app's child process, and its connection to
 * the server must reach the internet directly instead of looping back.
 */
class RealityVpnService : VpnService() {
    private val main = Handler(Looper.getMainLooper())
    private var worker: ExecutorService? = null
    private var tun: ParcelFileDescriptor? = null
    private var xray: Process? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_CONNECT -> start(readOptions(intent))
            ACTION_STOP -> shutdown()
        }
        return START_NOT_STICKY
    }

    override fun onRevoke() {
        shutdown()
        super.onRevoke()
    }

    override fun onDestroy() {
        shutdown()
        super.onDestroy()
    }

    private fun start(o: RealityEngine.Options) {
        if (tun != null || xray != null) teardown()
        RealityEngine.service = this
        RealityEngine.phase = RealityEngine.Phase.STARTING
        GvpnFamily.changed(this)
        val w = Executors.newSingleThreadExecutor().also { worker = it }
        w.execute {
            try {
                bringUp(o)
            } catch (_: InterruptedException) {
                // Stopped while starting: shutdown owns the cleanup.
            } catch (e: Exception) {
                fail(e.message ?: e.javaClass.simpleName)
            }
        }
    }

    /** Worker: Xray first, proven to reach the internet, then the interface. */
    private fun bringUp(o: RealityEngine.Options) {
        val port = freePort()
        val config = File(filesDir, XRAY_CONFIG)
        config.writeText(xrayConfig(o, port).toString())
        val process = ProcessBuilder(RealityEngine.binary(this).path, "run", "-c", config.path)
            .directory(filesDir)
            .redirectErrorStream(true)
            .start()
        xray = process
        // Xray writes its log to stdout; it must be read or Xray blocks.
        Thread {
            runCatching { process.inputStream.bufferedReader().forEachLine { Log.d(TAG, it) } }
        }.apply { isDaemon = true }.start()

        if (!awaitPort(port)) return fail("xray did not start")
        if (!probe(port)) return fail("server_unreachable")

        val pfd = try {
            builder(o).establish()
        } catch (e: Exception) {
            null
        } ?: return fail("no_consent")
        tun = pfd
        val hev = File(filesDir, HEV_CONFIG)
        hev.writeText(hevYaml(port))
        if (!TProxy.TProxyStartService(hev.absolutePath, pfd.fd)) return fail("tunnel did not start")
        RealityEngine.phase = RealityEngine.Phase.ON
        GvpnFamily.changed(this)
        watch(process)
    }

    /** Worker: ends the session if Xray exits on its own. */
    private fun watch(process: Process) {
        val code = process.waitFor()
        if (RealityEngine.service === this && RealityEngine.phase != RealityEngine.Phase.OFF) fail("xray exited ($code)")
    }

    private fun freePort(): Int = ServerSocket(0).use { it.localPort }

    private fun awaitPort(port: Int): Boolean {
        val deadline = System.currentTimeMillis() + XRAY_WAIT_MS
        while (System.currentTimeMillis() < deadline) {
            if (xray?.isAlive != true) return false
            val open = runCatching { Socket().use { it.connect(InetSocketAddress("127.0.0.1", port), 300) } }.isSuccess
            if (open) return true
            Thread.sleep(150)
        }
        return false
    }

    /**
     * One small request through Xray before the interface goes up: a server
     * that is blocked or down fails here, so the app can try the next way in
     * instead of showing Protected with nothing passing.
     */
    private fun probe(port: Int): Boolean = runCatching {
        val proxy = Proxy(Proxy.Type.SOCKS, InetSocketAddress("127.0.0.1", port))
        val c = URL(PROBE_URL).openConnection(proxy) as HttpURLConnection
        c.connectTimeout = PROBE_TIMEOUT_MS
        c.readTimeout = PROBE_TIMEOUT_MS
        try {
            c.responseCode.also { Log.d(TAG, "probe: HTTP $it") } in 200..399
        } finally {
            c.disconnect()
        }
    }.onFailure { Log.w(TAG, "probe failed: $it") }.getOrDefault(false)

    private fun builder(o: RealityEngine.Options): Builder = Builder().apply {
        setSession(SESSION_NAME)
        setMtu(MTU)
        addAddress(TUN_V4, 32)
        addRoute("0.0.0.0", 0)
        addAddress(TUN_V6, 128)
        addRoute("::", 0)
        addDnsServer(MAPDNS_V4)
        addDisallowedApplication(packageName)
        for (app in o.excludedApps) runCatching { addDisallowedApplication(app) }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) setMetered(false)
    }

    /** Main thread. Idempotent: every path that ends the session lands here. */
    fun shutdown() {
        teardown()
        stopSelf()
    }

    private fun teardown() {
        if (RealityEngine.service === this) {
            RealityEngine.phase = RealityEngine.Phase.OFF
            RealityEngine.service = null
        }
        runCatching { TProxy.TProxyStopService() }
        runCatching { tun?.close() }
        tun = null
        xray?.destroy()
        xray = null
        worker?.shutdownNow()
        worker = null
        GvpnFamily.changed(this)
    }

    private fun fail(reason: String) {
        Log.w(TAG, "Stealth (Reality) failed: $reason")
        RealityEngine.lastError = reason
        main.post { if (RealityEngine.service === this || RealityEngine.service == null) shutdown() }
    }

    /** Xray: SOCKS in on localhost, VLESS + Reality out, looking like Chrome. */
    private fun xrayConfig(o: RealityEngine.Options, socksPort: Int) = JSONObject()
        .put("log", JSONObject().put("loglevel", "warning").put("access", "none"))
        .put("inbounds", JSONArray().put(
            JSONObject()
                .put("listen", "127.0.0.1")
                .put("port", socksPort)
                .put("protocol", "socks")
                .put("settings", JSONObject().put("udp", true).put("auth", "noauth"))
                .put("sniffing", JSONObject().put("enabled", true).put("routeOnly", true)
                    .put("destOverride", JSONArray().put("http").put("tls"))),
        ))
        .put("outbounds", JSONArray().put(
            JSONObject()
                .put("protocol", "vless")
                .put("settings", JSONObject().put("vnext", JSONArray().put(
                    JSONObject()
                        .put("address", o.address)
                        .put("port", o.port)
                        .put("users", JSONArray().put(
                            JSONObject().put("id", o.uuid).put("encryption", "none").put("flow", o.flow),
                        )),
                )))
                .put("streamSettings", JSONObject()
                    .put("network", "tcp")
                    .put("security", "reality")
                    .put("realitySettings", JSONObject()
                        .put("serverName", o.serverName)
                        .put("fingerprint", "chrome")
                        .put("publicKey", o.publicKey)
                        .put("shortId", o.shortId)
                        .put("spiderX", "/"))),
        ))

    /**
     * hev-socks5-tunnel: every TCP connection and UDP flow on the interface
     * becomes a SOCKS5 request to Xray. mapdns hands out placeholder
     * addresses and remembers the names, so names are resolved by the
     * server, never by the local network.
     */
    private fun hevYaml(socksPort: Int) = """
        tunnel:
          mtu: $MTU
          ipv4: $TUN_V4
          ipv6: '$TUN_V6'
        socks5:
          port: $socksPort
          address: 127.0.0.1
          udp: 'udp'
        mapdns:
          address: $MAPDNS_V4
          port: 53
          network: 100.64.0.0
          netmask: 255.192.0.0
          cache-size: 10000
        misc:
          task-stack-size: 81920
          log-level: warn
    """.trimIndent()

    companion object {
        private const val TAG = "GvpnReality"
        const val ACTION_CONNECT = "com.mindberzerk.gvpn.stealth.CONNECT"
        const val ACTION_STOP = "com.mindberzerk.gvpn.stealth.STOP"

        private const val SESSION_NAME = "G VPN Stealth"
        private const val XRAY_CONFIG = "xray.json"
        private const val HEV_CONFIG = "hev-reality.yml"
        private const val MTU = 8500
        private const val TUN_V4 = "198.18.0.1"
        private const val TUN_V6 = "fc00::1"
        private const val MAPDNS_V4 = "198.18.0.2"
        private const val XRAY_WAIT_MS = 8_000L
        private const val PROBE_URL = "https://www.gstatic.com/generate_204"
        private const val PROBE_TIMEOUT_MS = 10_000

        private const val EXTRA_ADDRESS = "address"
        private const val EXTRA_PORT = "port"
        private const val EXTRA_UUID = "uuid"
        private const val EXTRA_PUBLIC_KEY = "public_key"
        private const val EXTRA_SHORT_ID = "short_id"
        private const val EXTRA_SERVER_NAME = "server_name"
        private const val EXTRA_FLOW = "flow"
        private const val EXTRA_EXCLUDED = "excluded"

        fun connectIntent(ctx: Context, o: RealityEngine.Options): Intent =
            Intent(ctx, RealityVpnService::class.java).setAction(ACTION_CONNECT)
                .putExtra(EXTRA_ADDRESS, o.address)
                .putExtra(EXTRA_PORT, o.port)
                .putExtra(EXTRA_UUID, o.uuid)
                .putExtra(EXTRA_PUBLIC_KEY, o.publicKey)
                .putExtra(EXTRA_SHORT_ID, o.shortId)
                .putExtra(EXTRA_SERVER_NAME, o.serverName)
                .putExtra(EXTRA_FLOW, o.flow)
                .putStringArrayListExtra(EXTRA_EXCLUDED, ArrayList(o.excludedApps))

        private fun readOptions(i: Intent) = RealityEngine.Options(
            address = i.getStringExtra(EXTRA_ADDRESS).orEmpty(),
            port = i.getIntExtra(EXTRA_PORT, 443),
            uuid = i.getStringExtra(EXTRA_UUID).orEmpty(),
            publicKey = i.getStringExtra(EXTRA_PUBLIC_KEY).orEmpty(),
            shortId = i.getStringExtra(EXTRA_SHORT_ID).orEmpty(),
            serverName = i.getStringExtra(EXTRA_SERVER_NAME).orEmpty(),
            flow = i.getStringExtra(EXTRA_FLOW) ?: "xtls-rprx-vision",
            excludedApps = i.getStringArrayListExtra(EXTRA_EXCLUDED).orEmpty(),
        )
    }
}
