package com.mindhunter.g_launcher.system

import com.mindhunter.g_launcher.cdn.CdnClient
import com.mindhunter.g_launcher.crypto.Ed25519
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * The phone guides from the admin: per phone family, the words on each row
 * between Android's settings list and G Launcher's switch.
 *
 * Signed and cached exactly like the sticker list (`StatusStickers.kt`): the
 * same key, the same generatedAt floor, an ETag so an unchanged list costs a
 * 304. Only text travels; every string is length capped and every field the
 * app does not know is dropped here, so a bad edit in the admin cannot reach
 * a person as anything but missing wording, which falls back to the bundled
 * guide.
 */
object PhoneGuides {

    private const val REMOTE_DIR = "g-launcher/guides"
    private const val DOC_NAME = "guides.json"
    private const val SIG_NAME = "guides.sig"
    private const val ETAG_NAME = "etag"
    private const val LOCAL_DIR = ".guides"
    private const val MAX_DOC_BYTES = 64 * 1024
    private const val SUPPORTED_FORMAT = 1
    private const val MAX_TEXT = 120

    private val KINDS = setOf("accessibility", "notifications")
    private val FAMILIES = setOf("samsung", "xiaomi", "transsion", "oppo", "android")
    private val SAFE_ID = Regex("^[a-z][a-z0-9-]{1,31}$")
    private val LANG = Regex("^[a-z]{2}(-[A-Z]{2})?$")

    @Volatile
    private var loaded: Pair<Long, JSONArray>? = null

    /** The verified guides as a JSON array string, refreshing first if asked. */
    fun json(client: CdnClient, packsRoot: File, keys: Map<String, ByteArray>, refresh: Boolean): String {
        loadCached(packsRoot, keys)
        if (refresh) refresh(client, packsRoot, keys)
        return (loaded?.second ?: JSONArray()).toString()
    }

    private fun loadCached(packsRoot: File, keys: Map<String, ByteArray>) {
        if (loaded != null) return
        val dir = File(packsRoot, LOCAL_DIR)
        val doc = File(dir, DOC_NAME)
        val sig = File(dir, SIG_NAME)
        if (!doc.isFile || !sig.isFile) return
        loaded = try {
            parseVerified(doc.readBytes(), sig.readBytes(), keys)
        } catch (_: Exception) {
            null
        }
    }

    private fun refresh(client: CdnClient, packsRoot: File, keys: Map<String, ByteArray>) {
        try {
            val dir = File(packsRoot, LOCAL_DIR).apply { mkdirs() }
            val etagFile = File(dir, ETAG_NAME)
            val etag = if (etagFile.isFile) etagFile.readText().trim().ifEmpty { null } else null
            val body = client.fetch("$REMOTE_DIR/$DOC_NAME", MAX_DOC_BYTES, etag)
            if (body !is CdnClient.Fetch.Body) return
            val sig = client.fetch("$REMOTE_DIR/$SIG_NAME", Ed25519.SIGNATURE_BYTES, null)
            if (sig !is CdnClient.Fetch.Body) return
            val fresh = parseVerified(body.bytes, sig.bytes, keys) ?: return
            val current = loaded
            // Older than ours: a stale edge or a replay.
            if (current != null && fresh.first < current.first) return
            File(dir, DOC_NAME).writeBytes(body.bytes)
            File(dir, SIG_NAME).writeBytes(sig.bytes)
            if (body.etag != null) etagFile.writeText(body.etag) else etagFile.delete()
            loaded = fresh
        } catch (_: Exception) {
            // Offline or malformed: keep what we have.
        }
    }

    private fun parseVerified(
        bytes: ByteArray,
        signature: ByteArray,
        keys: Map<String, ByteArray>,
    ): Pair<Long, JSONArray>? {
        if (bytes.size > MAX_DOC_BYTES || signature.size != Ed25519.SIGNATURE_BYTES) return null
        val root = JSONObject(String(bytes, Charsets.UTF_8))
        val key = keys[root.optString("keyId", "")] ?: return null
        if (!Ed25519.verify(key, bytes, signature)) return null
        if (root.optInt("formatVersion", -1) != SUPPORTED_FORMAT) return null
        val generatedAt = root.optLong("generatedAt", -1L)
        if (generatedAt <= 0L) return null

        val out = JSONArray()
        val arr = root.optJSONArray("guides") ?: return generatedAt to out
        for (i in 0 until arr.length()) {
            clean(arr.optJSONObject(i) ?: continue)?.let(out::put)
        }
        return generatedAt to out
    }

    /** One guide reduced to known, bounded fields; null when unusable. */
    private fun clean(o: JSONObject): JSONObject? {
        val id = o.optString("id")
        val kind = o.optString("kind")
        val family = o.optString("family")
        if (!SAFE_ID.matches(id) || kind !in KINDS || family !in FAMILIES) return null
        val steps = o.optJSONArray("steps") ?: return null
        val cleanSteps = JSONArray()
        for (i in 0 until minOf(steps.length(), 8)) {
            val s = steps.optJSONObject(i) ?: continue
            val label = texts(s.optJSONObject("label")) ?: continue
            cleanSteps.put(JSONObject().apply {
                put("label", label)
                put("toggle", s.optBoolean("toggle"))
                texts(s.optJSONObject("note"))?.let { put("note", it) }
            })
        }
        if (cleanSteps.length() == 0) return null
        return JSONObject().apply {
            put("id", id)
            put("kind", kind)
            put("family", family)
            put("minSdk", o.optInt("minSdk", 0).coerceIn(0, 99))
            put("maxSdk", o.optInt("maxSdk", 99).coerceIn(0, 99))
            put("steps", cleanSteps)
        }
    }

    /** A per-language string map with an English entry, each capped. */
    private fun texts(o: JSONObject?): JSONObject? {
        o ?: return null
        val out = JSONObject()
        for (lang in o.keys()) {
            if (!LANG.matches(lang)) continue
            val t = o.optString(lang).trim()
            if (t.isNotEmpty()) out.put(lang, t.take(MAX_TEXT))
        }
        return if (out.has("en")) out else null
    }
}
