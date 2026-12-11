package com.mindberzerk.gvpn.tor

import IPtProxy.Controller
import IPtProxy.IPtProxy
import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL

/**
 * How tor reaches the Tor network: directly, or through a bridge whose
 * traffic is disguised by a pluggable transport (IPtProxy, MIT).
 *
 * [DIRECT] is fastest. Where Tor is blocked, [SNOWFLAKE] (WebRTC through
 * volunteer browsers) usually gets through; [OBFS4] (random-looking traffic)
 * and [MEEK] (HTTPS to a CDN) are the next fallbacks. [WEBTUNNEL] looks like
 * an ordinary HTTPS site; its bridges are not public, so they come from Tor's
 * own per-country recommendation (see [Bridges.refreshRecommended]).
 * [CUSTOM] uses bridge lines the user supplied.
 */
enum class BridgeStage(val transport: String?, val stallMs: Long) {
    DIRECT(null, 30_000),
    SNOWFLAKE(IPtProxy.Snowflake, 60_000),
    OBFS4(IPtProxy.Obfs4, 45_000),
    MEEK(IPtProxy.MeekLite, 60_000),
    WEBTUNNEL("webtunnel", 60_000),
    CUSTOM(null, 60_000),
    ;

    /** Name reported to Dart and saved per network. */
    val id: String get() = name.lowercase()

    companion object {
        /** Fallback order for Automatic. */
        val auto = listOf(DIRECT, SNOWFLAKE, OBFS4, WEBTUNNEL, MEEK)

        /**
         * Order where Tor itself is blocked: no direct try, and WebTunnel
         * first, since obfs4 is widely blocked there (Russia, Iran).
         */
        val censored = listOf(WEBTUNNEL, SNOWFLAKE, OBFS4, MEEK)

        fun fromId(id: String?) = entries.firstOrNull { it.id == id }
    }
}

/**
 * Built-in bridges, the pluggable-transport controller, and the memory of
 * which stage worked on which kind of network.
 *
 * The built-in lines are Tor Browser's, as Orbot ships them
 * (guardianproject/orbot-android, assets/builtin-bridges.json, 2026-12-09),
 * in assets/tor/builtin-bridges.json. Refresh them when Tor rotates bridges.
 */
internal class Bridges(private val ctx: Context) {

    /** Bridge lines for [stage]; [custom] only for [BridgeStage.CUSTOM]. */
    fun lines(stage: BridgeStage, custom: List<String>): List<String> = when (stage) {
        BridgeStage.DIRECT -> emptyList()
        BridgeStage.CUSTOM -> custom.map { it.trim() }.filter { it.isNotEmpty() && !it.startsWith("#") }
        BridgeStage.SNOWFLAKE -> builtin("snowflake")
        BridgeStage.OBFS4 -> builtin("obfs4")
        BridgeStage.MEEK -> builtin("meek")
        BridgeStage.WEBTUNNEL -> recommended()?.webtunnel.orEmpty()
    }

    /** Whether [stage] has bridge lines to try; Direct needs none. */
    fun usable(stage: BridgeStage, custom: List<String>): Boolean =
        stage == BridgeStage.DIRECT || lines(stage, custom).isNotEmpty()

    /**
     * Tor's recommendation for the phone's country: whether Tor is censored
     * there, and WebTunnel bridge lines. Served by our list Worker, which
     * asks Tor's circumvention service so the phone never has to reach
     * torproject.org. Cached for six hours.
     */
    data class Recommended(val censored: Boolean, val webtunnel: List<String>)

    fun recommended(): Recommended? {
        val raw = prefs().getString(KEY_RECOMMENDED, null) ?: return null
        return runCatching {
            val j = JSONObject(raw)
            val lines = j.optJSONArray("webtunnel") ?: JSONArray()
            Recommended(j.optBoolean("censored"), List(lines.length()) { lines.getString(it) })
        }.getOrNull()
    }

    /**
     * Fetches [recommended] unless the saved copy is fresh. Blocking: call it
     * off the main thread. Any failure keeps the saved copy.
     */
    fun refreshRecommended() {
        val at = prefs().getLong(KEY_RECOMMENDED_AT, 0)
        if (System.currentTimeMillis() - at < RECOMMENDED_TTL_MS && recommended() != null) return
        for (base in LIST_BASES) {
            val body = runCatching { get("$base/tor/bridges") }.getOrNull() ?: continue
            val parsed = runCatching { parseRecommended(body) }.getOrNull() ?: continue
            prefs().edit()
                .putString(KEY_RECOMMENDED, parsed.toString())
                .putLong(KEY_RECOMMENDED_AT, System.currentTimeMillis())
                .apply()
            return
        }
    }

    /** `{censored, bridges: [{type, lines}]}` to `{censored, webtunnel: [...]}`. */
    private fun parseRecommended(body: String): JSONObject {
        val j = JSONObject(body)
        val webtunnel = JSONArray()
        val bridges = j.optJSONArray("bridges") ?: JSONArray()
        for (i in 0 until bridges.length()) {
            val b = bridges.getJSONObject(i)
            if (b.optString("type") != "webtunnel") continue
            val lines = b.optJSONArray("lines") ?: continue
            for (k in 0 until lines.length()) webtunnel.put(lines.getString(k))
        }
        return JSONObject().put("censored", j.optBoolean("censored")).put("webtunnel", webtunnel)
    }

    private fun get(url: String): String {
        val c = URL(url).openConnection() as HttpURLConnection
        c.connectTimeout = 6_000
        c.readTimeout = 8_000
        try {
            check(c.responseCode == 200) { "HTTP ${c.responseCode}" }
            return c.inputStream.bufferedReader().use { it.readText() }
        } finally {
            c.disconnect()
        }
    }

    /**
     * The torrc settings for [stage], starting each pluggable transport its
     * lines need. Keys and values are separate so the same list serves both
     * torrc (joined with a space) and SETCONF over the control port.
     */
    fun settings(stage: BridgeStage, custom: List<String>): List<Pair<String, String>> {
        val lines = lines(stage, custom)
        if (lines.isEmpty()) return listOf("UseBridges" to "0")
        val transports = lines.mapNotNull(::transportOf).distinct()
        return buildList {
            add("UseBridges" to "1")
            for (t in transports) add("ClientTransportPlugin" to "$t socks5 127.0.0.1:${start(t)}")
            for (line in lines) add("Bridge" to line)
        }
    }

    /** Starts [transport] once and returns its local SOCKS port. */
    private fun start(transport: String): Int = synchronized(Companion) {
        val c = controller ?: Controller(stateDir().path, false, false, "ERROR", null).also { controller = it }
        if (transport !in running) {
            c.start(transport, "")
            running += transport
        }
        c.port(transport).toInt().also { check(it > 0) { "$transport did not open a port" } }
    }

    /** Stops every running transport. The controller itself stays for the next session. */
    fun stopAll() = synchronized(Companion) {
        val c = controller ?: return@synchronized
        for (t in running) runCatching { c.stop(t) }
        running.clear()
    }

    /** What worked last on this kind of network (Wi-Fi or mobile), if anything. */
    fun remembered(): BridgeStage? =
        BridgeStage.fromId(prefs().getString(KEY_PREFIX + networkKind(), null))

    fun remember(stage: BridgeStage) {
        if (stage == BridgeStage.CUSTOM) return
        prefs().edit().putString(KEY_PREFIX + networkKind(), stage.id).apply()
    }

    private fun builtin(key: String): List<String> {
        val all = cache ?: JSONObject(
            ctx.assets.open(ASSET).bufferedReader().use { it.readText() },
        ).also { cache = it }
        val array = all.optJSONArray(key) ?: return emptyList()
        return List(array.length()) { array.getString(it) }
    }

    /** IPtProxy keeps transport state here: private, and never backed up. */
    private fun stateDir() = File(ctx.noBackupFilesDir, "pt_state").apply { mkdirs() }

    private fun networkKind(): String {
        val cm = ctx.getSystemService(ConnectivityManager::class.java)
        val caps = cm?.getNetworkCapabilities(cm.activeNetwork) ?: return "other"
        return when {
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "mobile"
            else -> "other"
        }
    }

    private fun prefs() = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    companion object {
        private const val ASSET = "tor/builtin-bridges.json"
        private const val PREFS = "gvpn_tor"
        private const val KEY_PREFIX = "worked."
        private const val KEY_RECOMMENDED = "recommended"
        private const val KEY_RECOMMENDED_AT = "recommended.at"
        private const val RECOMMENDED_TTL_MS = 6 * 3600_000L

        /** The server-list Worker, then its mindberzerk.com mirror. */
        private val LIST_BASES = listOf(
            "https://gvpn-servers.mindberzerk.workers.dev",
            "https://gvpn-servers.mindberzerk.com",
        )

        @Volatile
        private var cache: JSONObject? = null

        /**
         * ONE IPtProxy controller per process. gomobile tracks Go objects by
         * reference number, and a second controller fails its first start
         * with "trackGoRef called with Java refnum" (seen on the emulator).
         */
        private var controller: Controller? = null
        private val running = mutableSetOf<String>()

        /** Transport named by a bridge line, or null for a plain relay bridge ("1.2.3.4:443 FP"). */
        fun transportOf(line: String): String? {
            val first = line.trim().substringBefore(' ')
            return first.takeIf { it.isNotEmpty() && !first[0].isDigit() && !first.startsWith("[") }
        }
    }
}
