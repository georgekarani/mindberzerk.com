package com.mindhunter.g_launcher.icons

import android.graphics.Color
import com.mindhunter.g_launcher.cdn.CdnClient
import com.mindhunter.g_launcher.crypto.Ed25519
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Monthly Studio style drops: new [StudioRecipe]s delivered as data.
 *
 * ─── A SEPARATE SIGNED DOCUMENT, NOT AN INDEX ENTRY ─────────────────────────
 *
 * The pack index rejects itself whole on an unknown `packType`, so a "styles"
 * entry there would take the catalogue down on every phone older than this
 * build. Drops live beside it instead, at `g-launcher/studio/styles.json` with
 * `styles.sig`, signed by the same key and held to the same rules: a verified
 * signature, a `generatedAt` floor against replays, and a size cap.
 *
 * ─── LENIENT PER STYLE ──────────────────────────────────────────────────────
 *
 * One style naming a colour or shape this build does not know costs that
 * style, never the drop file: a later recipe field must not hide every earlier
 * drop from an older phone. `minAppVersion` is the deliberate version gate.
 *
 * Entitlement is not decided here. Drops are paid styles, unlocked in Dart by
 * the Studio product like the launch styles.
 */
object StudioDrops {

    private const val REMOTE_DIR = "g-launcher/studio"
    private const val DOC_NAME = "styles.json"
    private const val SIG_NAME = "styles.sig"
    private const val ETAG_NAME = "etag"
    private const val LOCAL_DIR = ".studio"
    private const val MAX_BYTES = 256 * 1024
    private const val SUPPORTED_FORMAT = 1
    private val SAFE_ID = Regex("^[a-z][A-Za-z0-9]{1,31}$")
    private val MONTH_DAY = Regex("^\\d{4}-\\d{2}-\\d{2}$")

    /** One drop as this phone verified it. [from] is `yyyy-MM-dd`. */
    data class Drop(
        val id: String,
        val from: String,
        val names: Map<String, String>,
        val recipe: StudioRecipe,
    )

    private class Loaded(val generatedAt: Long, val drops: List<Drop>) {
        val byId: Map<String, Drop> = drops.associateBy { it.id }
    }

    @Volatile
    private var loaded: Loaded? = null

    /** The verified recipe for [id], or null. Read on the icon IO threads. */
    fun recipe(id: String): StudioRecipe? = loaded?.byId?.get(id)?.recipe

    /** Every verified drop, in published order. */
    fun drops(): List<Drop> = loaded?.drops.orEmpty()

    /**
     * Read the cached drop file, if any. Cheap and idempotent: call it at
     * startup so icons wearing a drop render before any network.
     */
    fun loadCached(packsRoot: File, acceptedKeys: Map<String, ByteArray>, appVersion: Int) {
        if (loaded != null) return
        val dir = File(packsRoot, LOCAL_DIR)
        val doc = File(dir, DOC_NAME)
        val sig = File(dir, SIG_NAME)
        if (!doc.isFile || !sig.isFile) return
        loaded = try {
            parseVerified(doc.readBytes(), sig.readBytes(), acceptedKeys, appVersion)
        } catch (_: Exception) {
            null
        }
    }

    /**
     * Fetch the drop file if it changed, verify it and cache it. Returns true
     * when the set of drops changed. Never throws: a phone keeps what it has.
     */
    fun refresh(
        client: CdnClient,
        packsRoot: File,
        acceptedKeys: Map<String, ByteArray>,
        appVersion: Int,
        cancelled: AtomicBoolean = AtomicBoolean(false),
    ): Boolean = try {
        loadCached(packsRoot, acceptedKeys, appVersion)
        val dir = File(packsRoot, LOCAL_DIR).apply { mkdirs() }
        val etagFile = File(dir, ETAG_NAME)
        val etag = if (etagFile.isFile) etagFile.readText().trim().ifEmpty { null } else null

        when (val body = client.fetch("$REMOTE_DIR/$DOC_NAME", MAX_BYTES, etag, cancelled)) {
            is CdnClient.Fetch.Body -> {
                val sig = client.fetch("$REMOTE_DIR/$SIG_NAME", Ed25519.SIGNATURE_BYTES, null, cancelled)
                if (sig !is CdnClient.Fetch.Body) return false
                val fresh = parseVerified(body.bytes, sig.bytes, acceptedKeys, appVersion) ?: return false
                val current = loaded
                // Correctly signed but older than what we hold: a stale edge
                // or a replay. Keep ours.
                if (current != null && fresh.generatedAt < current.generatedAt) return false
                File(dir, DOC_NAME).writeBytes(body.bytes)
                File(dir, SIG_NAME).writeBytes(sig.bytes)
                if (body.etag != null) etagFile.writeText(body.etag) else etagFile.delete()
                val changed = current?.drops != fresh.drops
                loaded = fresh
                changed
            }
            else -> false
        }
    } catch (_: Exception) {
        false
    }

    /** The drops as JSON for the Dart side: id, from, names. */
    fun toJson(): String {
        val arr = JSONArray()
        for (d in drops()) {
            arr.put(
                JSONObject()
                    .put("id", d.id)
                    .put("from", d.from)
                    .put("names", JSONObject(d.names as Map<*, *>)),
            )
        }
        return arr.toString()
    }

    // ─── parsing ───────────────────────────────────────────────────────────

    private fun parseVerified(
        bytes: ByteArray,
        signature: ByteArray,
        acceptedKeys: Map<String, ByteArray>,
        appVersion: Int,
    ): Loaded? {
        if (bytes.size > MAX_BYTES || signature.size != Ed25519.SIGNATURE_BYTES) return null
        val text = String(bytes, Charsets.UTF_8)
        val root = JSONObject(text)
        // The keyId only picks which trusted key to try; naming one grants nothing.
        val key = acceptedKeys[root.optString("keyId", "")] ?: return null
        if (!Ed25519.verify(key, bytes, signature)) return null
        if (root.optInt("formatVersion", -1) != SUPPORTED_FORMAT) return null
        val generatedAt = root.optLong("generatedAt", -1L)
        if (generatedAt <= 0L) return null

        val arr = root.optJSONArray("styles") ?: return Loaded(generatedAt, emptyList())
        val seen = HashSet<String>()
        val drops = ArrayList<Drop>(arr.length())
        for (i in 0 until arr.length()) {
            val o = arr.optJSONObject(i) ?: continue
            val drop = parseDrop(o, appVersion) ?: continue
            if (drop.id in StudioStyles.builtInIds || !seen.add(drop.id)) continue
            drops.add(drop)
        }
        return Loaded(generatedAt, drops)
    }

    private fun parseDrop(o: JSONObject, appVersion: Int): Drop? {
        val id = o.optString("id", "")
        if (!SAFE_ID.matches(id)) return null
        if (o.optInt("minAppVersion", 0) > appVersion) return null
        val from = o.optString("from", "")
        if (!MONTH_DAY.matches(from)) return null
        val names = LinkedHashMap<String, String>()
        o.optJSONObject("names")?.let { n ->
            for (lang in n.keys()) {
                val v = n.optString(lang, "").trim()
                if (v.isNotEmpty() && v.length <= 40) names[lang] = v
            }
        }
        if ("en" !in names) return null
        val recipe = parseRecipe(id, o.optJSONObject("recipe") ?: return null) ?: return null
        return Drop(id, from, names, recipe)
    }

    /** A recipe from JSON, or null if any field names something unknown. */
    private fun parseRecipe(id: String, r: JSONObject): StudioRecipe? {
        val base = StudioRecipe(id)
        fun color(key: String): StudioColor? = r.optString(key, "").let { if (it.isEmpty()) null else parseColor(it) }
        fun hasBadColor(key: String) = r.has(key) && color(key) == null
        if (listOf("plate", "plateEnd", "ink", "outline").any(::hasBadColor)) return null
        fun unit(key: String, def: Float) = r.optDouble(key, def.toDouble()).toFloat().coerceIn(0f, 1f)

        val plateKind = when (r.optString("plateKind", "solid")) {
            "none" -> PlateKind.NONE
            "solid" -> PlateKind.SOLID
            "gradient" -> PlateKind.GRADIENT
            else -> return null
        }
        val shape = when (r.optString("shape", "inherit")) {
            "inherit" -> StudioShape.INHERIT
            "square" -> StudioShape.SQUARE
            "pill" -> StudioShape.PILL
            "blob" -> StudioShape.BLOB
            else -> return null
        }
        return base.copy(
            plateKind = plateKind,
            plate = color("plate") ?: base.plate,
            plateEnd = color("plateEnd"),
            plateAlpha = unit("plateAlpha", base.plateAlpha),
            ink = color("ink") ?: base.ink,
            shape = shape,
            rim = unit("rim", 0f),
            gloss = unit("gloss", 0f),
            innerShade = unit("innerShade", 0f),
            emboss = r.optBoolean("emboss", false),
            bevel = r.optBoolean("bevel", false),
            neon = r.optBoolean("neon", false),
            glow = r.optDouble("glow", 0.0).toFloat().coerceIn(0f, 0.15f),
            glyphShadow = r.optBoolean("glyphShadow", false),
            scanlines = r.optBoolean("scanlines", false),
            pixelGrid = r.optInt("pixelGrid", 0).let { if (it == 0) 0 else it.coerceIn(12, 48) },
            border = r.optDouble("border", 0.0).toFloat().coerceIn(0f, 0.12f),
            dropShadow = unit("dropShadow", 0f),
            tilt = r.optDouble("tilt", 0.0).toFloat().coerceIn(0f, 10f),
            inset = r.optDouble("inset", 1.0).toFloat().coerceIn(0.7f, 1f),
            outline = color("outline"),
            outlineWidth = r.optDouble("outlineWidth", 0.0).toFloat().coerceIn(0f, 0.06f),
            strokeScale = r.optDouble("strokeScale", 1.0).toFloat().coerceIn(0.6f, 1.8f),
        )
    }

    /** A named ink (`appLight`) or `#rrggbb`; null for anything else. */
    private fun parseColor(v: String): StudioColor? {
        if (v.length == 7 && v[0] == '#') {
            val rgb = v.substring(1).toIntOrNull(16) ?: return null
            return FixedColor(Color.rgb((rgb shr 16) and 0xFF, (rgb shr 8) and 0xFF, rgb and 0xFF))
        }
        return INKS[v]
    }

    /** Recipe spelling of each ink: the enum name in lower camel case. */
    private val INKS: Map<String, StudioInk> = StudioInk.values().associateBy { ink ->
        ink.name.lowercase().split('_').let { parts ->
            parts.first() + parts.drop(1).joinToString("") { it.replaceFirstChar(Char::uppercase) }
        }
    }
}
