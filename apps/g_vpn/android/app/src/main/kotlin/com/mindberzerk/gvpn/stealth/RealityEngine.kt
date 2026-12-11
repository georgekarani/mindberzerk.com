package com.mindberzerk.gvpn.stealth

import android.content.Context
import android.content.Intent
import com.mindberzerk.gvpn.TunnelEngine
import com.mindberzerk.gvpn.tor.TProxy
import java.io.File

/**
 * Stealth over VLESS + Reality: the connection looks like ordinary HTTPS to
 * a well-known site, down to that site's real certificate.
 *
 * Xray-core (libxray.so, MPL-2.0) runs as a child process with a local SOCKS
 * port; [RealityVpnService] owns the VPN interface and hands traffic to that
 * port through hev-socks5-tunnel, the way Onion mode hands it to Tor.
 *
 * The config travels as text, like a WireGuard config, so the rest of the
 * app (rules, last session, auto-connect) treats it the same:
 *
 *     [Interface]
 *     DNS = ...                      (optional, from Shield)
 *     ExcludedApplications = ...     (optional, from app rules)
 *     [Reality]
 *     Address = server host
 *     Port = 443
 *     UUID = ...
 *     PublicKey = ...
 *     ShortId = ...
 *     ServerName = the site it looks like
 *     Flow = xtls-rprx-vision
 */
object RealityEngine : TunnelEngine {
    data class Options(
        val address: String,
        val port: Int,
        val uuid: String,
        val publicKey: String,
        val shortId: String,
        val serverName: String,
        val flow: String,
        val excludedApps: List<String>,
    )

    enum class Phase { OFF, STARTING, ON }

    @Volatile
    var phase = Phase.OFF
        internal set

    /** Why the last start failed; null after a clean start. */
    @Volatile
    var lastError: String? = null
        internal set

    @Volatile
    internal var service: RealityVpnService? = null

    /** Whether this build carries Xray for this phone's ABI (arm64 and x86_64 only). */
    fun available(ctx: Context) = binary(ctx).canExecute()

    internal fun binary(ctx: Context) = File(ctx.applicationInfo.nativeLibraryDir, "libxray.so")

    /** True for a config written for this engine. */
    fun isReality(configText: String) = configText.lineSequence().any { it.trim().equals("[Reality]", ignoreCase = true) }

    /** Reads the [Reality] and [Interface] sections. Throws on a missing field. */
    fun parse(configText: String): Options {
        val values = HashMap<String, String>()
        var section = ""
        var excluded = emptyList<String>()
        for (raw in configText.lineSequence()) {
            val line = raw.substringBefore('#').trim()
            if (line.startsWith("[") && line.endsWith("]")) {
                section = line.lowercase()
                continue
            }
            val eq = line.indexOf('=')
            if (eq < 0) continue
            val key = line.substring(0, eq).trim().lowercase()
            val value = line.substring(eq + 1).trim()
            when (section) {
                "[interface]" -> if (key == "excludedapplications") {
                    excluded = value.split(',').map { it.trim() }.filter { it.isNotEmpty() }
                }
                "[reality]" -> values[key] = value
            }
        }
        fun need(key: String) = values[key]?.takeIf { it.isNotEmpty() } ?: throw IllegalArgumentException("Reality config has no $key")
        return Options(
            address = need("address"),
            port = need("port").toInt(),
            uuid = need("uuid"),
            publicKey = need("publickey"),
            shortId = values["shortid"].orEmpty(),
            serverName = need("servername"),
            flow = values["flow"] ?: "xtls-rprx-vision",
            excludedApps = excluded,
        )
    }

    /**
     * Starts the engine and waits until traffic flows or the start fails.
     * Blocking: call it from a worker thread. Throws with the reason on failure.
     */
    fun start(ctx: Context, configText: String) {
        val options = parse(configText)
        if (!available(ctx)) throw IllegalStateException("xray_unavailable")
        lastError = null
        phase = Phase.STARTING
        ctx.startService(RealityVpnService.connectIntent(ctx, options))
        val deadline = System.currentTimeMillis() + START_TIMEOUT_MS
        while (System.currentTimeMillis() < deadline) {
            when (phase) {
                Phase.ON -> return
                Phase.OFF -> throw IllegalStateException(lastError ?: "reality_failed")
                Phase.STARTING -> Thread.sleep(200)
            }
        }
        stop(ctx)
        throw IllegalStateException("timeout")
    }

    override fun isActive(ctx: Context) = phase != Phase.OFF

    override fun isConnected(ctx: Context) = phase == Phase.ON

    override fun traffic(ctx: Context): Pair<Long, Long>? {
        if (phase != Phase.ON) return null
        val s = runCatching { TProxy.TProxyGetStats() }.getOrNull() ?: return null
        if (s.size < 4) return null
        // hev counts at the VPN interface, as in Onion mode: rx is what it
        // wrote to the phone's apps (the download), tx what it read (the upload).
        return s[3] to s[1]
    }

    override fun stop(ctx: Context, force: Boolean) {
        if (phase == Phase.OFF && service == null) return
        ctx.startService(Intent(ctx, RealityVpnService::class.java).setAction(RealityVpnService.ACTION_STOP))
        val deadline = System.currentTimeMillis() + 5_000
        while (phase != Phase.OFF && System.currentTimeMillis() < deadline) Thread.sleep(100)
    }

    private const val START_TIMEOUT_MS = 25_000L
}
