package com.mindhunter.g_launcher.status

import android.content.Context
import android.content.res.Resources
import android.os.Build
import android.view.WindowInsets
import android.view.WindowManager

/**
 * Android's own status bar measurements on this phone, so the themed bar
 * starts as an exact copy: the same height, side padding, centre line, icon
 * and clock sizes, and low battery level.
 *
 * ─── READ FROM SYSTEM UI, NOT GUESSED ───────────────────────────────────────
 *
 * The values live in System UI's own resources (`com.android.systemui`),
 * which any app may read once the package is visible (`<queries>` in the
 * manifest). Phone makers keep AOSP's names, so Samsung, Xiaomi and the rest
 * answer with their own numbers. Anything a phone does not answer falls back
 * to values measured on that family's real bar.
 *
 * The height comes from the window insets ignoring visibility, which holds
 * the real bar even while it is hidden and includes a tall camera cutout;
 * the framework dimension alone is shorter on cutout phones and put every
 * icon about 4 dp above Android's centre line.
 */
internal class SystemBarMetrics private constructor(
    /** Whole bar height, px. */
    val height: Int,
    /** Space above the content row, px. The row is centred below it. */
    val padTop: Float,
    /** From the screen's left edge to the clock, px. */
    val padStart: Float,
    /** From the screen's right edge to the battery, px. */
    val padEnd: Float,
    /** System icon box, px; glyphs are drawn inside at Android's ink size. */
    val iconSize: Float,
    /** Clock text size, px. */
    val clockSize: Float,
    /** Android's low battery level, percent. */
    val lowLevel: Int,
    /**
     * Status icons this phone keeps out of its bar, by Android's slot names
     * (`alarm_clock`, `bluetooth`, `zen`, `volume`, `hotspot`, `airplane`,
     * `vpn`, `location`): the person's own choice, else the family's default.
     */
    val hiddenSlots: Set<String>,
) {
    /** Centre of the content row, px from the bar's top. */
    val mid: Float get() = centre ?: (padTop + (height - padTop) / 2f)

    /** A measured centre line for families that place the row themselves. */
    private var centre: Float? = null

    companion object {
        private const val SYSTEM_UI = "com.android.systemui"

        /** The visible ink of Android's 15 dp icon box: about 72% of it. */
        const val GLYPH_INK = 0.72f

        @Volatile
        private var cached: SystemBarMetrics? = null

        fun of(context: Context): SystemBarMetrics =
            cached ?: read(context, familyOf()).also { cached = it }

        /** The phone family from its maker, as the phone guides name them. */
        fun familyOf(maker: String = Build.MANUFACTURER): String = when (maker.lowercase()) {
            "samsung" -> "samsung"
            "xiaomi", "redmi", "poco" -> "xiaomi"
            "tecno", "infinix", "itel" -> "transsion"
            "oppo", "realme", "oneplus" -> "oppo"
            else -> "android"
        }

        /** The measurements as JSON pixels, for the Flutter bar on the desktop. */
        fun toJson(context: Context): org.json.JSONObject {
            val m = of(context)
            return org.json.JSONObject()
                .put("height", m.height)
                .put("padTop", m.padTop.toDouble())
                .put("mid", m.mid.toDouble())
                .put("padStart", m.padStart.toDouble())
                .put("padEnd", m.padEnd.toDouble())
                .put("icon", m.iconSize.toDouble())
                .put("clock", m.clockSize.toDouble())
                .put("low", m.lowLevel)
                .put("hidden", org.json.JSONArray(m.hiddenSlots.toList()))
        }

        /** Display or font size changed: measure again next time. */
        fun invalidate() {
            cached = null
        }

        /** The real bar height only, px; cheap enough for callers that need nothing else. */
        fun height(context: Context): Int {
            val res = context.resources
            val id = res.getIdentifier("status_bar_height", "dimen", "android")
            val dimen = if (id > 0) res.getDimensionPixelSize(id) else (24 * res.displayMetrics.density).toInt()
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return dimen
            val inset = try {
                context.getSystemService(WindowManager::class.java)
                    ?.currentWindowMetrics?.windowInsets
                    ?.getInsetsIgnoringVisibility(WindowInsets.Type.statusBars() or WindowInsets.Type.displayCutout())
                    ?.top ?: 0
            } catch (_: Exception) {
                0
            }
            return maxOf(dimen, inset)
        }

        private fun read(context: Context, family: String): SystemBarMetrics {
            val density = context.resources.displayMetrics.density
            fun dp(v: Float) = v * density
            val ui: Resources? = try {
                context.packageManager.getResourcesForApplication(SYSTEM_UI)
            } catch (_: Exception) {
                null
            }
            fun dimen(name: String): Float? {
                val r = ui ?: return null
                val id = r.getIdentifier(name, "dimen", SYSTEM_UI)
                if (id == 0) return null
                return try {
                    r.getDimension(id)
                } catch (_: Exception) {
                    null
                }
            }

            val res = context.resources
            val lowId = res.getIdentifier("config_lowBatteryWarningLevel", "integer", "android")
            val low = (if (lowId > 0) res.getInteger(lowId) else 15).coerceIn(5, 30)
            val barHeight = height(context)

            // One UI lays its bar out itself and ignores AOSP's dimens (the
            // S22 reports 4 dp padding and a 20 dp icon box). Values measured
            // on its real bar (S22, One UI 8): clock 24 dp in, battery 23 dp
            // from the edge, row centred 17.8 dp down, 15 dp icons and clock.
            if (family == "samsung") {
                val mid = dp(17.8f)
                return SystemBarMetrics(
                    height = maxOf(barHeight, (mid * 2).toInt()),
                    padTop = 0f,
                    padStart = dp(24f),
                    padEnd = dp(23f),
                    iconSize = dp(15f),
                    clockSize = dp(15f),
                    lowLevel = low,
                    hiddenSlots = hiddenSlots(context, family),
                ).apply { centre = mid }
            }

            val fallback = Fallback.of(family)
            val corner = dimen("rounded_corner_content_padding") ?: 0f
            // A phone whose System UI answers implausibly small paddings is
            // read as not answering.
            val start = dimen("status_bar_padding_start")?.plus(corner)
                ?.takeIf { it >= dp(12f) } ?: dp(fallback.start)
            val end = dimen("status_bar_padding_end")?.plus(corner)
                ?.takeIf { it >= dp(12f) } ?: dp(fallback.end)
            val top = dimen("status_bar_padding_top") ?: 0f
            val icon = dimen("status_bar_icon_size_sp")
                ?: dimen("status_bar_icon_drawing_size")
                ?: dimen("status_bar_icon_size")
                ?: dp(15f)
            val clock = dimen("status_bar_clock_size") ?: dp(14f)

            return SystemBarMetrics(
                height = barHeight,
                padTop = top,
                padStart = start,
                padEnd = end,
                iconSize = icon.coerceIn(dp(12f), dp(17f)),
                clockSize = clock.coerceIn(dp(11f), dp(17f)),
                lowLevel = low,
                hiddenSlots = hiddenSlots(context, family),
            )
        }

        /**
         * Android's own list of hidden status icons (`icon_blacklist`). Newer
         * Android may refuse the read to apps; then the family's default,
         * as seen on its real bar: One UI shows no alarm icon.
         */
        private fun hiddenSlots(context: Context, family: String): Set<String> {
            val listed = try {
                android.provider.Settings.Secure.getString(context.contentResolver, "icon_blacklist")
            } catch (_: Exception) {
                null
            }
            val own = listed?.split(',')?.map { it.trim() }?.filter { it.isNotEmpty() }?.toSet().orEmpty()
            // One UI keeps the alarm out of its bar by its own rule, not
            // through Android's list (seen on the S22: alarm set, no icon).
            return when (family) {
                "samsung" -> own + "alarm_clock"
                else -> own
            }
        }
    }

    /** Side padding measured on each family's own bar, dp, for phones that hide System UI's values. */
    private class Fallback(val start: Float, val end: Float) {
        companion object {
            fun of(family: String) = when (family) {
                "samsung" -> Fallback(24f, 23f)
                "xiaomi" -> Fallback(22f, 20f)
                "transsion" -> Fallback(20f, 18f)
                "oppo" -> Fallback(22f, 20f)
                else -> Fallback(16f, 14f)
            }
        }
    }
}
