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
import java.net.InetSocketAddress
import java.net.Proxy
import java.net.Socket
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
    /** Control connection to tor in its own process; null until it answers. */
    @Volatile
    private var control: TorControl? = null

    @Volatile
    private var bound = false
    private var options: TorEngine.Options? = null

    /** Pluggable transports and built-in bridges for this session. */
    private var bridges: Bridges? = null

    /** Stages to try, in order; Automatic has several, any other mode one. */
    @Volatile private var plan: List<BridgeStage> = emptyList()
    private var stageIndex = 0

    /** Relay fingerprint to country, so each circuit costs at most three lookups. */
    private val countryOf = HashMap<String, String>()

    /**
     * Circuit id of the last stream seen open. Streams are short (a lookup
     * lasts a second), so it is sampled every poll and kept between them:
     * it is the best record of which circuit traffic is really using.
     */
    @Volatile
    private var streamCircuit: String? = null

    /** Circuits built before the last NEWNYM: no new stream will use them. */
    @Volatile
    private var staleCircuits: Set<String> = emptySet()

    /** tor's SOCKS port, the one the tunnel uses; 0 before it opens. */
    @Volatile
    private var socksPort = 0

    /**
     * Binding is what keeps TorService (and so tor) running in the ":tor"
     * process. The binder itself is not used: it is in-process only.
     */
    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder) {
            background { bringUp() }
        }

        override fun onServiceDisconnected(name: ComponentName) {
            // tor's process died underneath us: nothing left to carry traffic.
            control = null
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
        streamCircuit = null
        staleCircuits = emptySet()
        socksPort = 0
        TorEngine.service = this
        TorEngine.phase = TorEngine.Phase.STARTING
        worker = Executors.newSingleThreadExecutor()
        val b = Bridges(this).also { bridges = it }
        plan = planFor(o, b)
        stageIndex = 0
        TorEngine.bridge = plan.first().id
        GvpnFamily.changed(this)
        // Off the main thread: starting a transport opens a local port.
        background {
            // Tor's advice for this country can reorder Automatic (and is
            // where WebTunnel bridges come from), so fetch it first.
            if (o.bridgeMode == MODE_AUTO || o.bridgeMode == BridgeStage.WEBTUNNEL.id) {
                b.refreshRecommended()
                plan = planFor(o, b)
                TorEngine.bridge = plan.first().id
            }
            try {
                writeTorrc(o, plan.first())
            } catch (e: Exception) {
                return@background fail("torrc: ${e.message}")
            }
            // A tor killed last session leaves its socket file behind.
            TorControl.clearStaleSocket(this)
            bound = bindService(Intent(this, TorService::class.java), connection, Context.BIND_AUTO_CREATE)
            if (!bound) fail("tor service unavailable")
        }
    }

    /**
     * Automatic starts with whatever worked last on this kind of network,
     * then falls back through the rest in order. Any other mode is one stage.
     */
    private fun planFor(o: TorEngine.Options, b: Bridges): List<BridgeStage> {
        if (o.bridgeMode == MODE_CUSTOM && o.customBridges.isNotEmpty()) return listOf(BridgeStage.CUSTOM)
        // Test of the fallback itself: always from DIRECT, nothing remembered.
        if (simulatingBlock(o)) return BridgeStage.auto.filter { b.usable(it, o.customBridges) }
        if (o.bridgeMode != MODE_AUTO) return listOf(BridgeStage.fromId(o.bridgeMode) ?: BridgeStage.DIRECT)
        val order = if (b.recommended()?.censored == true) BridgeStage.censored else BridgeStage.auto
        val usable = order.filter { b.usable(it, o.customBridges) }
        val first = b.remembered()?.takeIf { b.usable(it, o.customBridges) } ?: usable.first()
        return listOf(first) + usable.filter { it != first }
    }

    /** Worker: waits for tor's SOCKS port, then raises the interface and the tunnel. */
    private fun bringUp() {
        control = TorControl.connect(this, SOCKS_WAIT_MS) { TorEngine.phase == TorEngine.Phase.OFF }
            ?: return fail("tor did not open its control socket")
        val socks = awaitSocksPort() ?: return fail("tor did not open its SOCKS port")
        socksPort = socks
        TorEngine.httpTunnelPort = control?.httpTunnelPort() ?: 0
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
            val port = control?.socksPort() ?: 0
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
        var lastProgress = -1
        var lastProgressAt = System.currentTimeMillis()
        while (TorEngine.phase != TorEngine.Phase.OFF && TorEngine.service === this) {
            val control = control
            if (control == null) {
                Thread.sleep(POLL_MS)
                continue
            }
            if (TorEngine.phase == TorEngine.Phase.STARTING) {
                val progress = bootstrapProgress(control.getInfo("status/bootstrap-phase"))
                val now = System.currentTimeMillis()
                if (progress != null) TorEngine.bootstrapPercent = progress
                when {
                    progress == 100 -> {
                        TorEngine.phase = TorEngine.Phase.ON
                        // Only Automatic learns: a stage the user forced says
                        // nothing about what this network needs.
                        if (plan.size > 1 && !simulatingBlock(currentOptions())) bridges?.remember(plan[stageIndex])
                        GvpnFamily.changed(this)
                        probeCircuit()
                    }
                    progress != null && progress > lastProgress -> {
                        lastProgress = progress
                        lastProgressAt = now
                    }
                    // No progress for this stage's patience: the network is
                    // likely blocking it. Move on without restarting tor.
                    now - lastProgressAt > plan[stageIndex].stallMs && stageIndex < plan.lastIndex -> {
                        nextStage(control)
                        lastProgress = -1
                        lastProgressAt = now
                    }
                }
            } else {
                sampleStreams(control)
            }
            if (TorEngine.phase == TorEngine.Phase.ON && System.currentTimeMillis() - lastCircuitAt > CIRCUIT_EVERY_MS) {
                lastCircuitAt = System.currentTimeMillis()
                currentCircuit(control)?.let { TorEngine.circuit = it }
            }
            Thread.sleep(POLL_MS)
        }
    }

    /**
     * Switches a running tor to the next stage over the control port.
     * SETCONF replaces every Bridge and ClientTransportPlugin line at once;
     * toggling DisableNetwork around it makes tor bootstrap again through
     * the new path.
     */
    private fun nextStage(control: TorControl) {
        val o = options ?: return
        val b = bridges ?: return
        stageIndex++
        val stage = plan[stageIndex]
        Log.i(TAG, "Onion mode: no progress, trying ${stage.id}")
        val settings = b.settings(stage, o.customBridges).map { (k, v) -> "$k $v" }
        // Tor Browser's order: take tor offline, swap the way in, then back
        // online. Without the pause tor keeps its half-built state from the
        // old path and can stall (seen at 75% on the emulator).
        control.setConf(listOf("DisableNetwork 1"))
        control.setConf(settings)
        // The simulated block covers direct connections only; a real censor
        // cannot see inside a bridge's disguised traffic, so lift it here.
        if (simulatingBlock(o)) control.resetConf(listOf("ReachableAddresses"))
        control.setConf(listOf("DisableNetwork 0"))
        TorEngine.bridge = stage.id
        TorEngine.bootstrapPercent = 0
    }

    private fun currentOptions(): TorEngine.Options = options ?: TorEngine.Options(null, emptyList())

    /** [MODE_SIMULATE_BLOCK], honoured only in debuggable builds. */
    private fun simulatingBlock(o: TorEngine.Options): Boolean =
        o.bridgeMode == MODE_SIMULATE_BLOCK &&
            (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0

    /** NEWNYM: tor closes its circuits and builds new ones (new exit, new IP). */
    fun newIdentity(): Boolean {
        val control = control ?: return false
        return runCatching {
            // Every circuit open now is one no new stream will take.
            staleCircuits = control.getInfo("circuit-status")
                ?.lineSequence()
                ?.mapNotNull { it.trim().split(' ').firstOrNull()?.takeIf(String::isNotEmpty) }
                ?.toSet()
                .orEmpty()
            control.signal("NEWNYM")
            streamCircuit = null
            TorEngine.circuit = emptyList()
            TorEngine.exitIp = null
            probeCircuit()
        }.isSuccess
    }

    /**
     * Opens one short connection through the tunnel's SOCKS port, so tor
     * picks the circuit the device's next traffic will share (same listener,
     * same isolation) and the exit is known at once, not at the user's next
     * page. Background thread; failures only delay the answer.
     */
    private fun probeCircuit() {
        val port = socksPort.takeIf { it > 0 } ?: return
        Thread {
            runCatching {
                Socket(Proxy(Proxy.Type.SOCKS, InetSocketAddress("127.0.0.1", port))).use { socket ->
                    socket.connect(InetSocketAddress.createUnresolved(PROBE_HOST, 443), PROBE_TIMEOUT_MS)
                    control?.let(::sampleStreams)
                }
            }
        }.apply { isDaemon = true }.start()
    }

    /**
     * The circuit traffic is using, as country codes guard to exit: the one
     * carrying the newest open stream, else the newest built general one.
     * After NEWNYM the old circuits stay BUILT until they idle out, so the
     * streams are what tell the current exit apart.
     */
    private fun currentCircuit(control: TorControl): List<String>? {
        val status = control.getInfo("circuit-status") ?: return null
        val built = status.lineSequence()
            .map { it.trim().split(' ') }
            .filter { it.size > 2 && it[1] == "BUILT" && it.any { f -> f == "PURPOSE=GENERAL" } }
            .filter { it[0] !in staleCircuits }
            // Directory fetches ride one-hop circuits that are also GENERAL.
            .filter { it[2].count { c -> c == ',' } >= 2 }
            .toList()
        val inUse = streamCircuit
        val circuit = built.lastOrNull { it[0] == inUse } ?: built.lastOrNull()
        val fingerprints = circuit?.get(2)?.split(',')?.map { it.substringBefore('~').removePrefix("$") } ?: return null
        // The exit's address is what sites see, near enough: relays almost
        // always exit from the address they relay on.
        TorEngine.exitIp = relayAddress(control, fingerprints.last())
        return fingerprints.map { fp ->
            // Only answers are cached: a relay tor has no descriptor for yet
            // is asked again on the next pass.
            countryOf[fp] ?: relayCountry(control, fp)?.also { countryOf[fp] = it } ?: "??"
        }
    }

    /** Keeps the circuit of the newest open stream ("StreamID Status CircuitID Target"). */
    private fun sampleStreams(control: TorControl) {
        control.getInfo("stream-status")
            ?.lineSequence()
            ?.map { it.trim().split(' ') }
            ?.lastOrNull { it.size > 2 && it[1] == "SUCCEEDED" && it[2] != "0" }
            ?.let { streamCircuit = it[2] }
    }

    /**
     * The relay's address from its "r" line. The field moves with the
     * consensus flavor ("r nick id digest date time IP ..." in ns, no digest
     * in microdesc, which clients use), so take the first IPv4 field.
     */
    private fun relayAddress(control: TorControl, fingerprint: String): String? =
        control.getInfo("ns/id/$fingerprint")
            ?.lineSequence()
            ?.firstOrNull { it.startsWith("r ") }
            ?.split(' ')
            ?.firstOrNull { IPV4.matches(it) }

    private fun relayCountry(control: TorControl, fingerprint: String): String? {
        val ip = relayAddress(control, fingerprint) ?: return null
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
            TorEngine.exitIp = null
            TorEngine.bridge = null
            TorEngine.httpTunnelPort = 0
            TorEngine.service = null
        }
        runCatching { TProxy.TProxyStopService() }
        runCatching { tun?.close() }
        tun = null
        control?.close()
        control = null
        if (bound) {
            runCatching { unbindService(connection) }
            bound = false
            // Then end tor's process outright; see TorControl.killTorProcess.
            TorControl.killTorProcess(this)
        }
        bridges?.stopAll()
        bridges = null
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

    private fun writeTorrc(o: TorEngine.Options, stage: BridgeStage) {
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
            bridges?.settings(stage, o.customBridges)?.forEach { (k, v) -> add("$k $v") }
            // Debug builds only: act like a network that blocks Tor. Every
            // relay is unreachable, so DIRECT stalls and Automatic must fall
            // back over SETCONF; nextStage lifts this once on a bridge.
            if (simulatingBlock(o)) add("ReachableAddresses reject *:*")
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
        private const val EXTRA_BRIDGE_MODE = "bridge_mode"
        private const val EXTRA_CUSTOM_BRIDGES = "custom_bridges"

        /** Bridge modes from Dart: these two, or a [BridgeStage.id]. */
        const val MODE_AUTO = "auto"
        const val MODE_CUSTOM = "custom"

        /** Debug builds only: Automatic on a simulated Tor-blocking network. */
        const val MODE_SIMULATE_BLOCK = "auto-blocked"

        private const val SESSION_NAME = "G VPN Onion"
        private const val HEV_CONFIG = "hev-socks5-tunnel.yml"
        private const val MTU = 8500
        private const val TUN_V4 = "198.18.0.1"
        private const val TUN_V6 = "fc00::1"
        private const val MAPDNS_V4 = "198.18.0.2"
        private const val SOCKS_WAIT_MS = 20_000L
        private const val POLL_MS = 500L
        private const val CIRCUIT_EVERY_MS = 3_000L

        /** Where [probeCircuit] connects: Tor's own site, so nothing new learns of the user. */
        private const val PROBE_HOST = "check.torproject.org"
        private const val PROBE_TIMEOUT_MS = 30_000

        private val IPV4 = Regex("""^\d{1,3}(\.\d{1,3}){3}$""")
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
                .putExtra(EXTRA_BRIDGE_MODE, o.bridgeMode)
                .putStringArrayListExtra(EXTRA_CUSTOM_BRIDGES, ArrayList(o.customBridges))

        private fun readOptions(intent: Intent) = TorEngine.Options(
            exitCountry = intent.getStringExtra(EXTRA_EXIT),
            excludedApps = intent.getStringArrayListExtra(EXTRA_EXCLUDED).orEmpty(),
            bridgeMode = intent.getStringExtra(EXTRA_BRIDGE_MODE) ?: MODE_AUTO,
            customBridges = intent.getStringArrayListExtra(EXTRA_CUSTOM_BRIDGES).orEmpty(),
        )
    }
}
