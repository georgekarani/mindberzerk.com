package com.mindberzerk.gvpn.tor

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.util.Log
import com.mindberzerk.gvpn.GvpnFamily
import org.torproject.jni.GeoipUtils
import org.torproject.jni.TorService
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * The VPN interface for Onion mode. See [TorEngine] for the overall shape.
 *
 * Lifecycle: [ACTION_CONNECT] writes torrc, binds TorService (which starts
 * tor), waits for its SOCKS port, raises the interface and starts the
 * tunnel. A worker then watches bootstrap and the circuit until [shutdown].
 *
 * G VPN's own package is excluded from the interface. That is required, not
 * a preference: tor runs inside this app, and its connections to relays must
 * reach the internet directly rather than loop back into itself.
 */
class TorVpnService : VpnService() {
    private val main = Handler(Looper.getMainLooper())
    private var worker: ExecutorService? = null
    private var tun: ParcelFileDescriptor? = null
    private var tor: TorService? = null
    private var bound = false
    private var options: TorEngine.Options? = null

    /** Relay fingerprint to country, so each circuit costs at most three lookups. */
    private val countryOf = HashMap<String, String>()

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder) {
            tor = (binder as TorService.LocalBinder).service
            background { bringUp() }
        }

        override fun onServiceDisconnected(name: ComponentName) {
            // tor exited underneath us (crash or OOM): nothing left to carry traffic.
            tor = null
            fail("tor stopped")
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_CONNECT -> start(readOptions(intent))
            ACTION_STOP -> shutdown()
        }
        return START_NOT_STICKY
    }

    override fun onRevoke() {
        // Another VPN app took over, or the user revoked consent in Settings.
        shutdown()
        super.onRevoke()
    }

    override fun onDestroy() {
        shutdown()
        super.onDestroy()
    }

    // ── start ──────────────────────────────────────────────────────────────

    private fun start(o: TorEngine.Options) {
        // A second start while running replaces the first cleanly.
        if (bound || tun != null) teardown()
        options = o
        countryOf.clear()
        TorEngine.service = this
        TorEngine.phase = TorEngine.Phase.STARTING
        worker = Executors.newSingleThreadExecutor()
        try {
            writeTorrc(o)
        } catch (e: Exception) {
            return fail("torrc: ${e.message}")
        }
        bound = bindService(Intent(this, TorService::class.java), connection, Context.BIND_AUTO_CREATE)
        if (!bound) fail("tor service unavailable")
        GvpnFamily.changed(this)
    }

    /** Worker: waits for tor's SOCKS port, then raises the interface and the tunnel. */
    private fun bringUp() {
        val socks = awaitSocksPort() ?: return fail("tor did not open its SOCKS port")
        val o = options ?: return
        val pfd = try {
            builder(o).establish()
        } catch (e: Exception) {
            null
        } ?: return fail("no_consent")
        tun = pfd

        val config = File(filesDir, HEV_CONFIG)
        config.writeText(hevYaml(socks))
        if (!TProxy.TProxyStartService(config.absolutePath, pfd.fd)) return fail("tunnel did not start")
        watch()
    }

    private fun awaitSocksPort(): Int? {
        val deadline = System.currentTimeMillis() + SOCKS_WAIT_MS
        while (System.currentTimeMillis() < deadline && TorEngine.phase != TorEngine.Phase.OFF) {
            val port = tor?.socksPort ?: 0
            if (port > 0) return port
            Thread.sleep(200)
        }
        return null
    }

    private fun builder(o: TorEngine.Options): Builder = Builder().apply {
        setSession(SESSION_NAME)
        setMtu(MTU)
        addAddress(TUN_V4, 32)
        addRoute("0.0.0.0", 0)
        // IPv6 is routed in too, so nothing leaks around Tor on v6 networks.
        addAddress(TUN_V6, 128)
        addRoute("::", 0)
        addDnsServer(MAPDNS_V4)
        addDisallowedApplication(packageName)
        for (app in o.excludedApps) runCatching { addDisallowedApplication(app) }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) setMetered(false)
    }

    // ── while running ──────────────────────────────────────────────────────

    /** Worker loop: bootstrap progress until 100, then the circuit, until stopped. */
    private fun watch() {
        var lastCircuitAt = 0L
        while (TorEngine.phase != TorEngine.Phase.OFF && TorEngine.service === this) {
            val control = tor
            if (control == null) {
                Thread.sleep(POLL_MS)
                continue
            }
            if (TorEngine.phase == TorEngine.Phase.STARTING) {
                val progress = bootstrapProgress(control.getInfo("status/bootstrap-phase"))
                if (progress != null) TorEngine.bootstrapPercent = progress
                if (progress == 100) {
                    TorEngine.phase = TorEngine.Phase.ON
                    GvpnFamily.changed(this)
                }
            } else if (System.currentTimeMillis() - lastCircuitAt > CIRCUIT_EVERY_MS) {
                lastCircuitAt = System.currentTimeMillis()
                currentCircuit(control)?.let { TorEngine.circuit = it }
            }
            Thread.sleep(POLL_MS)
        }
    }

    /** NEWNYM: tor closes its circuits and builds new ones (new exit, new IP). */
    fun newIdentity(): Boolean {
        val control = tor?.torControlConnection ?: return false
        return runCatching {
            control.signal("NEWNYM")
            TorEngine.circuit = emptyList()
        }.isSuccess
    }

    /** The newest built general-purpose circuit, as country codes guard to exit. */
    private fun currentCircuit(control: TorService): List<String>? {
        val status = control.getInfo("circuit-status") ?: return null
        val hops = status.lineSequence()
            .map { it.trim().split(' ') }
            .filter { it.size > 2 && it[1] == "BUILT" && it.any { f -> f == "PURPOSE=GENERAL" } }
            .lastOrNull()
            ?.get(2)
            ?.split(',')
            ?: return null
        return hops.map { hop ->
            val fp = hop.substringBefore('~').removePrefix("$")
            countryOf.getOrPut(fp) { relayCountry(control, fp) ?: "??" }
        }
    }

    /** "r nick id digest date time IP ORPort DirPort": the address is field 6. */
    private fun relayCountry(control: TorService, fingerprint: String): String? {
        val ns = control.getInfo("ns/id/$fingerprint") ?: return null
        val ip = ns.lineSequence().firstOrNull { it.startsWith("r ") }?.split(' ')?.getOrNull(6) ?: return null
        return control.getInfo("ip-to-country/$ip")?.trim()?.lowercase()?.takeIf { it.length == 2 }
    }

    // ── stop ───────────────────────────────────────────────────────────────

    /** Main thread. Idempotent: every path that ends Onion mode lands here. */
    fun shutdown() {
        teardown()
        stopSelf()
    }

    /** Releases the tunnel, the interface and tor, leaving the service itself alive. */
    private fun teardown() {
        if (TorEngine.service === this) {
            TorEngine.phase = TorEngine.Phase.OFF
            TorEngine.bootstrapPercent = 0
            TorEngine.circuit = emptyList()
            TorEngine.service = null
        }
        runCatching { TProxy.TProxyStopService() }
        runCatching { tun?.close() }
        tun = null
        if (bound) {
            // Unbinding is what stops tor: TorService runs only while bound.
            runCatching { unbindService(connection) }
            bound = false
        }
        tor = null
        worker?.shutdownNow()
        worker = null
        GvpnFamily.changed(this)
    }

    private fun fail(reason: String) {
        Log.w(TAG, "Onion mode failed: $reason")
        TorEngine.lastError = reason
        main.post { if (TorEngine.service === this || TorEngine.service == null) shutdown() }
    }

    /**
     * Runs [block] on the worker. Stopping interrupts the worker mid-sleep,
     * which is expected and must not reach the thread's crash handler.
     */
    private fun background(block: () -> Unit) {
        worker?.execute {
            try {
                block()
            } catch (_: InterruptedException) {
                // Stopped while waiting: shutdown already owns the cleanup.
            } catch (e: Exception) {
                fail(e.message ?: e.javaClass.simpleName)
            }
        }
    }

    // ── config ─────────────────────────────────────────────────────────────

    private fun writeTorrc(o: TorEngine.Options) {
        // Country lookups (exit choice, circuit map) need tor's GeoIP files.
        if (!GeoipUtils.getGeoIPFile(this).exists() || !GeoipUtils.getGeoIP6File(this).exists()) {
            GeoipUtils.overwriteGeoIPFiles(this)
        }
        val lines = buildList {
            add("ClientOnly 1")
            add("AvoidDiskWrites 1")
            add("ClientUseIPv6 1")
            add(GeoipUtils.getGeoIPTorrcString(this@TorVpnService))
            add(GeoipUtils.getGeoIP6TorrcString(this@TorVpnService))
            o.exitCountry?.takeIf { it.matches(COUNTRY) }?.let {
                add("ExitNodes {$it}")
                add("StrictNodes 1")
            }
        }
        TorService.getTorrc(this).writeText(lines.joinToString("\n", postfix = "\n"))
    }

    /**
     * hev-socks5-tunnel settings. mapdns answers every DNS query on
     * [MAPDNS_V4] with an address from 100.64/10 and remembers the name, so
     * the SOCKS request carries the NAME and the exit relay resolves it.
     */
    private fun hevYaml(socksPort: Int) = """
        tunnel:
          mtu: $MTU
          ipv4: $TUN_V4
          ipv6: '$TUN_V6'
        socks5:
          port: $socksPort
          address: 127.0.0.1
          udp: 'tcp'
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
        private const val TAG = "GvpnTor"
        const val ACTION_CONNECT = "com.mindberzerk.gvpn.tor.CONNECT"
        const val ACTION_STOP = "com.mindberzerk.gvpn.tor.STOP"
        private const val EXTRA_EXIT = "exit"
        private const val EXTRA_EXCLUDED = "excluded"

        private const val SESSION_NAME = "G VPN Onion"
        private const val HEV_CONFIG = "hev-socks5-tunnel.yml"
        private const val MTU = 8500
        private const val TUN_V4 = "198.18.0.1"
        private const val TUN_V6 = "fc00::1"
        private const val MAPDNS_V4 = "198.18.0.2"
        private const val SOCKS_WAIT_MS = 20_000L
        private const val POLL_MS = 500L
        private const val CIRCUIT_EVERY_MS = 3_000L
        private val COUNTRY = Regex("^[a-z]{2}$")
        private val PROGRESS = Regex("PROGRESS=(\\d+)")

        /** "NOTICE BOOTSTRAP PROGRESS=45 TAG=... SUMMARY=..." to 45. */
        internal fun bootstrapProgress(phase: String?): Int? =
            phase?.let { PROGRESS.find(it)?.groupValues?.get(1)?.toIntOrNull()?.coerceIn(0, 100) }

        fun connectIntent(ctx: Context, o: TorEngine.Options): Intent =
            Intent(ctx, TorVpnService::class.java)
                .setAction(ACTION_CONNECT)
                .putExtra(EXTRA_EXIT, o.exitCountry)
                .putStringArrayListExtra(EXTRA_EXCLUDED, ArrayList(o.excludedApps))

        private fun readOptions(intent: Intent) = TorEngine.Options(
            exitCountry = intent.getStringExtra(EXTRA_EXIT),
            excludedApps = intent.getStringArrayListExtra(EXTRA_EXCLUDED).orEmpty(),
        )
    }
}
