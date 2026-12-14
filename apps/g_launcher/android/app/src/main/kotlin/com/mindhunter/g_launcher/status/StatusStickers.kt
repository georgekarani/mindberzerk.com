package com.mindhunter.g_launcher.status

import com.mindhunter.g_launcher.cdn.CdnClient
import com.mindhunter.g_launcher.crypto.Ed25519
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Status bar sticker packs: characters that sit beside the clock and on the
 * battery, delivered as data so the app ships with none of them.
 *
 * ─── ONE SIGNED DOCUMENT, FILES FETCHED ON DEMAND ───────────────────────────
 *
 * Like `StudioDrops`, the list lives beside the pack index rather than in it
 * (`g-launcher/status/stickers.json` + `stickers.sig`), because the index
 * rejects itself whole on an unknown pack type. Unlike drops, a pack also has
 * files, and those are NOT fetched with the list: a phone downloads only the
 * pack it wears, when it first wears it. That is what keeps both the APK and
 * the daily sync from growing with the catalogue.
 *
 * Each file is pinned in the signed document by size and SHA-256, so the
 * files themselves need no signature: a byte that differs from what was
 * signed fails the hash and the whole pack is thrown away.
 *
 * ─── LENIENT PER PACK ───────────────────────────────────────────────────────
 *
 * A pack with an unknown role, an unsafe path or a file over the size budget
 * costs that pack, never the document, for the reason drops give.
 */
object StatusStickers {

    private const val REMOTE_DIR = "g-launcher/status"
    private const val DOC_NAME = "stickers.json"
    private const val SIG_NAME = "stickers.sig"
    private const val ETAG_NAME = "etag"
    private const val LOCAL_DIR = ".status"
    private const val READY_MARKER = ".ok"
    private const val MAX_DOC_BYTES = 128 * 1024
    private const val SUPPORTED_FORMAT = 1

    /** The budget a whole pack must fit in. The admin refuses bigger packs too. */
    const val MAX_PACK_BYTES = 150 * 1024

    private val SAFE_ID = Regex("^[a-z][a-z0-9-]{1,31}$")
    private val SAFE_FILE = Regex("^[a-z0-9][a-z0-9_-]{0,40}\\.(svg|png|webp)$")
    private val DAY = Regex("^\\d{4}-\\d{2}-\\d{2}$")
    private val HEX_COLOR = Regex("^#[0-9a-fA-F]{6}$")
    private val SHA256 = Regex("^[0-9a-f]{64}$")

    /**
     * What a file is for. `buddy` stands beside the clock; rider, happy,
     * sleepy and charging ride the battery, picked by its level (see the Dart
     * side, `StickerRole`). The rest dress the bar itself: `battery` is a
     * frame drawn over the level, `background` fills the bar, and `wifi`,
     * `cell` and `mute` replace those icons.
     */
    private val ROLES = setOf(
        "buddy", "rider", "happy", "sleepy", "charging",
        "battery", "background", "wifi", "cell", "mute",
    )

    private val BATTERY_STYLES = setOf("pill", "outline", "segments", "capsule", "ascii", "image")
    private val PERCENT_PLACES = setOf("inside", "beside", "none")
    private val ICON_STYLES = setOf("filled", "rounded", "outlined")
    private val BG_KINDS = setOf("none", "color", "image")
    private val BG_FITS = setOf("cover", "repeat")
    private val CATEGORIES = setOf("cute", "linux", "seasonal")

    data class PackFile(val role: String, val path: String, val sha256: String, val bytes: Long)

    data class Pack(
        val id: String,
        val version: Int,
        val from: String,
        val tier: String,
        val accent: String,
        val names: Map<String, String>,
        val defaultFor: List<String>,
        val files: List<PackFile>,
        /** The bar's look, already reduced to known fields. See [parseBar]. */
        val bar: JSONObject,
        /** The picker's shelf: cute, linux or seasonal. Unknown reads as cute. */
        val category: String,
    )

    /**
     * Which icon sets and battery shapes need Studio, as the admin set them.
     * Null when the list carries none, so the app's own defaults apply.
     */
    private class Loaded(val generatedAt: Long, val packs: List<Pack>, val studio: JSONObject? = null) {
        val byId: Map<String, Pack> = packs.associateBy { it.id }
    }

    @Volatile
    private var loaded: Loaded? = null

    /** Read the cached list, if any. Cheap and idempotent. */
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
     * Fetch the list if it changed, verify it and cache it. Never throws: a
     * phone offline keeps what it has. Files are not touched here.
     */
    fun refresh(
        client: CdnClient,
        packsRoot: File,
        acceptedKeys: Map<String, ByteArray>,
        appVersion: Int,
        cancelled: AtomicBoolean = AtomicBoolean(false),
    ) {
        try {
            loadCached(packsRoot, acceptedKeys, appVersion)
            val dir = File(packsRoot, LOCAL_DIR).apply { mkdirs() }
            val etagFile = File(dir, ETAG_NAME)
            val etag = if (etagFile.isFile) etagFile.readText().trim().ifEmpty { null } else null

            val body = client.fetch("$REMOTE_DIR/$DOC_NAME", MAX_DOC_BYTES, etag, cancelled)
            if (body !is CdnClient.Fetch.Body) return
            val sig = client.fetch("$REMOTE_DIR/$SIG_NAME", Ed25519.SIGNATURE_BYTES, null, cancelled)
            if (sig !is CdnClient.Fetch.Body) return
            val fresh = parseVerified(body.bytes, sig.bytes, acceptedKeys, appVersion) ?: return
            // Correctly signed but older than what we hold: a stale edge or a
            // replay. Keep ours.
            val current = loaded
            if (current != null && fresh.generatedAt < current.generatedAt) return
            File(dir, DOC_NAME).writeBytes(body.bytes)
            File(dir, SIG_NAME).writeBytes(sig.bytes)
            if (body.etag != null) etagFile.writeText(body.etag) else etagFile.delete()
            loaded = fresh
        } catch (_: Exception) {
            // Keep what we have.
        }
    }

    /**
     * The folder holding pack [id]'s verified files, downloading them first if
     * this phone does not have this version yet. Null when the pack is unknown
     * or any file fails, in which case nothing partial is left behind.
     */
    fun ensure(client: CdnClient, packsRoot: File, id: String, cancelled: AtomicBoolean = AtomicBoolean(false)): File? {
        val pack = loaded?.byId?.get(id) ?: return null
        val ready = readyDir(packsRoot, pack)
        if (File(ready, READY_MARKER).isFile) return ready

        val packDir = File(File(packsRoot, LOCAL_DIR), pack.id)
        val staging = File(packDir, "v${pack.version}.part")
        staging.deleteRecursively()
        staging.mkdirs()
        try {
            for (f in pack.files) {
                val target = File(staging, f.path)
                val error = client.download("$REMOTE_DIR/${pack.id}/v${pack.version}/${f.path}", target, f.bytes, cancelled)
                if (error != null || sha256Of(target) != f.sha256) {
                    staging.deleteRecursively()
                    return null
                }
            }
            File(staging, READY_MARKER).writeText(pack.version.toString())
            ready.deleteRecursively()
            if (!staging.renameTo(ready)) {
                staging.deleteRecursively()
                return null
            }
            // Older versions of this pack are dead weight once the new one is
            // whole. Only this pack's folder is touched.
            packDir.listFiles()?.forEach { if (it != ready) it.deleteRecursively() }
            return ready
        } catch (_: Exception) {
            staging.deleteRecursively()
            return null
        }
    }

    /**
     * The list as JSON for the Dart side, with each pack's local folder when
     * its current version is already on the phone. [barHeightPx] travels with
     * it so the custom bar can sit exactly where Android's did.
     */
    fun toJson(packsRoot: File, barHeightPx: Int, androidBar: JSONObject? = null): String {
        val arr = JSONArray()
        for (p in loaded?.packs.orEmpty()) {
            val dir = readyDir(packsRoot, p)
            val files = JSONObject()
            for (f in p.files) files.put(f.role, f.path)
            arr.put(
                JSONObject()
                    .put("id", p.id)
                    .put("version", p.version)
                    .put("from", p.from)
                    .put("tier", p.tier)
                    .put("accent", p.accent)
                    .put("names", JSONObject(p.names as Map<*, *>))
                    .put("defaultFor", JSONArray(p.defaultFor))
                    .put("files", files)
                    .put("bar", p.bar)
                    .put("category", p.category)
                    .put("dir", if (File(dir, READY_MARKER).isFile) dir.absolutePath else JSONObject.NULL),
            )
        }
        return JSONObject().put("barHeightPx", barHeightPx).put("packs", arr)
            .put("androidBar", androidBar ?: JSONObject.NULL)
            .put("studio", loaded?.studio ?: JSONObject.NULL).toString()
    }

    // ─── internals ─────────────────────────────────────────────────────────

    private fun readyDir(packsRoot: File, pack: Pack): File =
        File(File(File(packsRoot, LOCAL_DIR), pack.id), "v${pack.version}")

    private fun sha256Of(file: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buf = ByteArray(16 * 1024)
            while (true) {
                val n = input.read(buf)
                if (n < 0) break
                md.update(buf, 0, n)
            }
        }
        return md.digest().joinToString("") { "%02x".format(it) }
    }

    private fun parseVerified(
        bytes: ByteArray,
        signature: ByteArray,
        acceptedKeys: Map<String, ByteArray>,
        appVersion: Int,
    ): Loaded? {
        if (bytes.size > MAX_DOC_BYTES || signature.size != Ed25519.SIGNATURE_BYTES) return null
        val root = JSONObject(String(bytes, Charsets.UTF_8))
        // The keyId only picks which trusted key to try; naming one grants nothing.
        val key = acceptedKeys[root.optString("keyId", "")] ?: return null
        if (!Ed25519.verify(key, bytes, signature)) return null
        if (root.optInt("formatVersion", -1) != SUPPORTED_FORMAT) return null
        val generatedAt = root.optLong("generatedAt", -1L)
        if (generatedAt <= 0L) return null

        val studio = parseStudio(root.optJSONObject("studio"))
        val arr = root.optJSONArray("packs") ?: return Loaded(generatedAt, emptyList(), studio)
        val seen = HashSet<String>()
        val packs = ArrayList<Pack>(arr.length())
        for (i in 0 until arr.length()) {
            val pack = parsePack(arr.optJSONObject(i) ?: continue, appVersion) ?: continue
            if (seen.add(pack.id)) packs.add(pack)
        }
        return Loaded(generatedAt, packs, studio)
    }

    /** Two short lists of style names, capped; anything else is dropped. */
    private fun parseStudio(o: JSONObject?): JSONObject? {
        o ?: return null
        val out = JSONObject()
        for (key in listOf("iconSets", "batteryShapes")) {
            val arr = o.optJSONArray(key) ?: continue
            val kept = JSONArray()
            for (i in 0 until minOf(arr.length(), 32)) {
                val v = arr.optString(i, "")
                if (v.matches(Regex("[a-z0-9_-]{1,24}"))) kept.put(v)
            }
            out.put(key, kept)
        }
        return out
    }

    private fun parsePack(o: JSONObject, appVersion: Int): Pack? {
        val id = o.optString("id", "")
        if (!SAFE_ID.matches(id)) return null
        if (o.optInt("minAppVersion", 0) > appVersion) return null
        val version = o.optInt("version", 0)
        if (version < 1) return null
        val from = o.optString("from", "")
        if (!DAY.matches(from)) return null
        val tier = o.optString("tier", "free")
        if (tier != "free" && tier != "studio") return null
        val accent = o.optString("accent", "#3DDC84")
        if (!HEX_COLOR.matches(accent)) return null

        val names = LinkedHashMap<String, String>()
        o.optJSONObject("names")?.let { n ->
            for (lang in n.keys()) {
                val v = n.optString(lang, "").trim()
                if (v.isNotEmpty() && v.length <= 32) names[lang] = v
            }
        }
        if ("en" !in names) return null

        val defaultFor = ArrayList<String>()
        o.optJSONArray("defaultFor")?.let { d ->
            for (i in 0 until d.length()) d.optString(i, "").takeIf { it.isNotEmpty() && it.length <= 64 }?.let(defaultFor::add)
        }

        val filesJson = o.optJSONArray("files") ?: return null
        val files = ArrayList<PackFile>(filesJson.length())
        val roles = HashSet<String>()
        var total = 0L
        for (i in 0 until filesJson.length()) {
            val f = filesJson.optJSONObject(i) ?: return null
            val role = f.optString("role", "")
            val path = f.optString("path", "")
            val sha = f.optString("sha256", "")
            val size = f.optLong("bytes", -1L)
            if (role !in ROLES || !roles.add(role)) return null
            if (!SAFE_FILE.matches(path) || !SHA256.matches(sha) || size <= 0L) return null
            total += size
            files.add(PackFile(role, path, sha, size))
        }
        // A pack needs something to put on the battery; the buddy is optional.
        if ("rider" !in roles || total > MAX_PACK_BYTES) return null
        val category = o.optString("category", "cute").takeIf { it in CATEGORIES } ?: "cute"
        return Pack(id, version, from, tier, accent, names, defaultFor, files, parseBar(o.optJSONObject("bar"), roles), category)
    }

    /**
     * The bar's look: background, battery, icons and clock.
     *
     * Rebuilt field by field from what this build knows, so the Dart side only
     * ever sees values it can draw. A value this build does not understand is
     * dropped and that part falls back to the default look, rather than the
     * pack being lost: a later style name must not blank a pack on an older
     * phone. An image style whose file is missing from the pack falls back too.
     */
    private fun parseBar(o: JSONObject?, roles: Set<String>): JSONObject {
        val out = JSONObject()
        if (o == null) return out
        fun color(src: JSONObject, key: String, dst: JSONObject) {
            val v = src.optString(key, "")
            if (HEX_COLOR.matches(v)) dst.put(key, v)
        }
        fun unit(src: JSONObject, key: String, dst: JSONObject) {
            if (src.has(key)) dst.put(key, src.optDouble(key, 1.0).coerceIn(0.0, 1.0))
        }

        o.optJSONObject("background")?.let { b ->
            val bg = JSONObject()
            val kind = b.optString("kind", "none")
            if (kind in BG_KINDS && (kind != "image" || "background" in roles)) bg.put("kind", kind)
            color(b, "color", bg)
            unit(b, "alpha", bg)
            b.optString("fit", "").takeIf { it in BG_FITS }?.let { bg.put("fit", it) }
            out.put("background", bg)
        }
        o.optJSONObject("battery")?.let { b ->
            val bat = JSONObject()
            val style = b.optString("style", "pill")
            if (style in BATTERY_STYLES && (style != "image" || "battery" in roles)) bat.put("style", style)
            for (k in listOf("frame", "fill", "low", "text")) color(b, k, bat)
            b.optString("percent", "").takeIf { it in PERCENT_PLACES }?.let { bat.put("percent", it) }
            if (b.has("segments")) bat.put("segments", b.optInt("segments", 5).coerceIn(3, 10))
            // Where the level is drawn inside an image frame, as fractions of
            // its width and height: left, top, right, bottom.
            b.optJSONArray("inset")?.takeIf { it.length() == 4 }?.let { a ->
                val inset = JSONArray()
                for (i in 0 until 4) inset.put(a.optDouble(i, 0.0).coerceIn(0.0, 0.45))
                bat.put("inset", inset)
            }
            out.put("battery", bat)
        }
        o.optJSONObject("icons")?.let { i ->
            val icons = JSONObject()
            i.optString("style", "").takeIf { it in ICON_STYLES }?.let { icons.put("style", it) }
            color(i, "color", icons)
            out.put("icons", icons)
        }
        o.optJSONObject("clock")?.let { c ->
            val clock = JSONObject()
            color(c, "color", clock)
            if (c.has("bold")) clock.put("bold", c.optBoolean("bold", false))
            if (c.has("mono")) clock.put("mono", c.optBoolean("mono", false))
            out.put("clock", clock)
        }
        return out
    }
}
