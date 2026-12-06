package com.mindhunter.g_launcher.icons

import android.graphics.Bitmap
import android.graphics.BlurMaskFilter
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffColorFilter
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.drawable.Drawable

/**
 * Studio styles: generated icon looks (Glass, Neon, Pixel and the rest) drawn
 * over whatever glyph a tier already knows for an app.
 *
 * ─── A STYLE IS A RECIPE, NOT A RENDERER ────────────────────────────────────
 *
 * Every style is the same handful of moves in different amounts: a plate, an
 * ink, and a few finishes (rim, gloss, glow, shadow, border, tilt, pixel grid).
 * So one function draws them all from a [StudioRecipe], and a new style is a
 * new row of numbers rather than new drawing code. That is what lets later
 * styles arrive as data.
 *
 * ─── WHERE THE GLYPH COMES FROM ─────────────────────────────────────────────
 *
 * The style does not choose the drawing, the tiers do. A line or bold pack
 * gives paths; an app with nothing in any pack gives its own art, used as a
 * silhouette; an old non-adaptive icon has no separable art, so it is drawn
 * in its own colours on the plate. See [StudioGlyph].
 *
 * Pure and stateless like [IconRenderer], because the cache's IO pool calls it
 * from two threads.
 */
object StudioRenderer {

    /** Share of the canvas a glyph spans, matching IconRenderer's keyline. */
    private const val GLYPH_RATIO = 0.58f

    /** Same floor IconRenderer.renderGlyph uses, so a hairline pack reads. */
    private const val MIN_STROKE = 1f / 26f

    /** How far a silhouette is overscanned: adaptive layers are 108 over 72. */
    private const val ADAPTIVE_OVERSCAN = 1.5f

    /** Draw [glyph] in [recipe], shaped by [base] unless the recipe overrides. */
    fun render(
        recipe: StudioRecipe,
        glyph: StudioGlyph,
        base: IconStyle,
        appColor: Int,
        accent: Int,
        sizePx: Int,
        seed: Int,
        renderer: IconRenderer,
    ): Bitmap {
        val s = sizePx.toFloat()
        val c = s / 2f
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        canvas.save()
        // Tilt alternates by app, so a grid of stickers looks hand placed
        // rather than uniformly crooked.
        if (recipe.tilt != 0f) {
            canvas.rotate(if (seed and 1 == 0) -recipe.tilt else recipe.tilt, c, c)
        }
        if (recipe.inset != 1f) canvas.scale(recipe.inset, recipe.inset, c, c)

        val shape = shapePath(recipe.shape, base, sizePx, seed, renderer)
        val plateShape = if (recipe.border > 0f) scaled(shape, 1f - recipe.border * 2f, c) else shape

        // ─── UNDER THE PLATE: SHADOW, BORDER, EMBOSS ─────────────────────────
        if (recipe.dropShadow > 0f) {
            val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = if (recipe.border > 0f) Color.WHITE else resolve(recipe.plate, appColor, accent)
                setShadowLayer(s * 0.06f, 0f, s * 0.035f, Color.argb((255 * recipe.dropShadow).toInt(), 0, 0, 0))
            }
            canvas.drawPath(shape, p)
        } else if (recipe.border > 0f) {
            canvas.drawPath(shape, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE })
        }
        if (recipe.emboss) {
            val dark = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = 0x59000000
                maskFilter = BlurMaskFilter(s * 0.05f, BlurMaskFilter.Blur.NORMAL)
            }
            val light = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = 0x73FFFFFF
                maskFilter = BlurMaskFilter(s * 0.05f, BlurMaskFilter.Blur.NORMAL)
            }
            canvas.drawPath(offset(shape, s * 0.04f), dark)
            canvas.drawPath(offset(shape, -s * 0.03f), light)
        }

        // ─── THE PLATE ───────────────────────────────────────────────────────
        canvas.save()
        canvas.clipPath(plateShape)
        when (recipe.plateKind) {
            PlateKind.NONE -> Unit
            PlateKind.SOLID -> canvas.drawColor(withAlpha(resolve(recipe.plate, appColor, accent), recipe.plateAlpha))
            PlateKind.GRADIENT -> canvas.drawPaint(Paint(Paint.ANTI_ALIAS_FLAG).apply {
                shader = LinearGradient(
                    0f, 0f, s, s,
                    resolve(recipe.plate, appColor, accent),
                    resolve(recipe.plateEnd ?: recipe.plate, appColor, accent),
                    Shader.TileMode.CLAMP,
                )
            })
        }
        if (recipe.scanlines) {
            val line = Paint().apply { color = 0x1739FF7A }
            var y = 0f
            val step = maxOf(3f, s / 40f)
            while (y < s) {
                canvas.drawRect(0f, y, s, y + step / 3f, line)
                y += step
            }
        }
        if (recipe.innerShade > 0f) {
            val a = (255 * recipe.innerShade).toInt()
            canvas.drawPaint(Paint().apply {
                shader = LinearGradient(
                    0f, 0f, 0f, s,
                    intArrayOf(Color.argb(a, 255, 255, 255), Color.TRANSPARENT, Color.argb(a, 0, 0, 0)),
                    floatArrayOf(0f, 0.45f, 1f),
                    Shader.TileMode.CLAMP,
                )
            })
        }
        if (recipe.gloss > 0f) {
            // A hard edge at the middle is what reads as gloss rather than as
            // a soft gradient: the reflection of a window, not a light.
            val a = (255 * recipe.gloss).toInt()
            canvas.drawPaint(Paint().apply {
                shader = LinearGradient(
                    0f, 0f, 0f, s,
                    intArrayOf(Color.argb(a, 255, 255, 255), Color.argb(a / 5, 255, 255, 255), Color.TRANSPARENT, Color.TRANSPARENT),
                    floatArrayOf(0f, 0.48f, 0.5f, 1f),
                    Shader.TileMode.CLAMP,
                )
            })
        }
        if (recipe.bevel) {
            val w = s * 0.07f
            val hi = Paint().apply { color = 0x59FFFFFF }
            val lo = Paint().apply { color = 0x59000000 }
            canvas.drawRect(0f, 0f, s, w, hi)
            canvas.drawRect(0f, 0f, w, s, hi)
            canvas.drawRect(0f, s - w, s, s, lo)
            canvas.drawRect(s - w, 0f, s, s, lo)
        }
        canvas.restore()

        // ─── ON THE PLATE'S EDGE: RIM, NEON TUBE, OUTLINE ────────────────────
        if (recipe.rim > 0f) {
            val width = maxOf(1f, s * 0.022f)
            val a = (255 * recipe.rim).toInt()
            canvas.drawPath(scaled(plateShape, (s - width) / s, c), Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = width
                shader = LinearGradient(
                    0f, 0f, 0f, s,
                    intArrayOf(Color.argb(a, 255, 255, 255), Color.argb(a / 3, 255, 255, 255), Color.argb(a / 2, 255, 255, 255)),
                    floatArrayOf(0f, 0.55f, 1f),
                    Shader.TileMode.CLAMP,
                )
            })
        }
        if (recipe.neon) {
            val tube = scaled(plateShape, 0.94f, c)
            val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = s * 0.05f
                color = appColor
                maskFilter = BlurMaskFilter(s * 0.09f, BlurMaskFilter.Blur.NORMAL)
            }
            canvas.drawPath(tube, glowPaint)
            canvas.drawPath(tube, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = s * 0.022f
                color = blend(appColor, Color.WHITE, 0.2f)
            })
        }
        val outline = recipe.outline
        if (outline != null) {
            canvas.drawPath(scaled(plateShape, 0.97f, c), Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = s * recipe.outlineWidth
                strokeJoin = Paint.Join.ROUND
                color = resolve(outline, appColor, accent)
            })
        }

        // ─── THE GLYPH ───────────────────────────────────────────────────────
        val ink = resolve(recipe.ink, appColor, accent)
        if (glyph is StudioGlyph.Artwork) {
            drawArtwork(canvas, glyph.drawable, sizePx)
        } else {
            val layer = glyphLayer(glyph, base, sizePx, recipe.strokeScale)
            val alpha = layer.extractAlpha()
            layer.recycle()
            if (recipe.glyphShadow) {
                canvas.drawBitmap(alpha, s * 0.035f, s * 0.035f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = appColor })
            }
            if (recipe.glow > 0f) {
                canvas.drawBitmap(alpha, 0f, 0f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = ink
                    maskFilter = BlurMaskFilter(s * recipe.glow, BlurMaskFilter.Blur.NORMAL)
                })
            }
            canvas.drawBitmap(alpha, 0f, 0f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = ink })
            alpha.recycle()
        }
        canvas.restore()

        // ─── PIXEL GRID LAST, OVER EVERYTHING ────────────────────────────────
        //
        // Down to a coarse grid and back up with filtering off: the plate, the
        // bevel and the glyph all land on the same pixel lattice, which is what
        // makes it read as 8-bit art rather than a blurry small icon.
        if (recipe.pixelGrid > 0) {
            val small = Bitmap.createScaledBitmap(bitmap, recipe.pixelGrid, recipe.pixelGrid, true)
            val big = Bitmap.createScaledBitmap(small, sizePx, sizePx, false)
            small.recycle()
            bitmap.recycle()
            return big
        }
        return bitmap
    }

    /**
     * The colour an app is known by, from its own art.
     *
     * The DOMINANT VIVID hue, not the average. Averaging Chrome's red, yellow
     * and green gives brown, and averaging a red logo with its white ground
     * gives pink; neither is the colour anyone knows the app by. So the whole
     * icon (background under foreground) is sampled small, grey and dark
     * pixels are dropped, the rest are bucketed by hue, and the fullest bucket
     * wins. Its average is then lifted so a style built on it stays vivid.
     *
     * Brand packs cannot answer this: a line pack's colour is the DISTRO's
     * tint, and every app would come out the accent.
     */
    fun appColorOf(icon: ExtractedIcon?, fallback: Int): Int {
        if (icon == null) return fallback
        val probe = 24
        val bmp = Bitmap.createBitmap(probe, probe, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        for (d in listOfNotNull(icon.background, icon.foreground)) {
            d.setBounds(0, 0, probe, probe)
            d.draw(canvas)
        }
        val buckets = 12
        val count = IntArray(buckets)
        val sums = Array(buckets) { FloatArray(3) }
        val hsv = FloatArray(3)
        for (y in 0 until probe) for (x in 0 until probe) {
            val p = bmp.getPixel(x, y)
            if (Color.alpha(p) < 128) continue
            Color.colorToHSV(p, hsv)
            if (hsv[1] < 0.35f || hsv[2] < 0.25f) continue
            val b = ((hsv[0] / 360f) * buckets).toInt().coerceIn(0, buckets - 1)
            count[b]++
            sums[b][0] += Color.red(p).toFloat()
            sums[b][1] += Color.green(p).toFloat()
            sums[b][2] += Color.blue(p).toFloat()
        }
        bmp.recycle()
        val best = count.indices.maxByOrNull { count[it] } ?: return fallback
        if (count[best] < 6) return fallback
        val n = count[best].toFloat()
        return vivid(Color.rgb((sums[best][0] / n).toInt(), (sums[best][1] / n).toInt(), (sums[best][2] / n).toInt()))
    }

    /** [color] with saturation and brightness floored, so it reads as a colour. */
    private fun vivid(color: Int): Int {
        val hsv = FloatArray(3)
        Color.colorToHSV(color, hsv)
        hsv[1] = maxOf(hsv[1], 0.65f)
        hsv[2] = maxOf(hsv[2], 0.78f)
        return Color.HSVToColor(hsv)
    }

    // ─── internals ─────────────────────────────────────────────────────────

    private fun glyphLayer(glyph: StudioGlyph, base: IconStyle, sizePx: Int, strokeScale: Float): Bitmap {
        val s = sizePx.toFloat()
        val layer = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(layer)
        when (glyph) {
            is StudioGlyph.Paths -> {
                val extent = s * GLYPH_RATIO * base.foregroundScale
                val scale = extent / glyph.viewBox
                val off = (s - extent) / 2f
                val m = Matrix().apply {
                    setScale(scale, scale)
                    postTranslate(off, off)
                }
                val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.WHITE
                    if (glyph.stroked) {
                        style = Paint.Style.STROKE
                        strokeCap = Paint.Cap.ROUND
                        strokeJoin = Paint.Join.ROUND
                        strokeWidth = maxOf(glyph.strokeWidth * scale, s * MIN_STROKE) * strokeScale
                    } else {
                        style = Paint.Style.FILL
                    }
                }
                for (p in glyph.paths) canvas.drawPath(Path(p).apply { transform(m) }, paint)
            }
            is StudioGlyph.Silhouette -> {
                val extent = (s * ADAPTIVE_OVERSCAN * base.foregroundScale).toInt()
                val off = (sizePx - extent) / 2
                val d = glyph.drawable
                val previous = d.colorFilter
                d.colorFilter = PorterDuffColorFilter(Color.WHITE, PorterDuff.Mode.SRC_IN)
                d.setBounds(off, off, off + extent, off + extent)
                d.draw(canvas)
                d.colorFilter = previous
            }
            is StudioGlyph.Artwork -> Unit
        }
        return layer
    }

    private fun drawArtwork(canvas: Canvas, d: Drawable, sizePx: Int) {
        val extent = (sizePx * 0.66f).toInt()
        val off = (sizePx - extent) / 2
        d.setBounds(off, off, off + extent, off + extent)
        d.draw(canvas)
    }

    private fun shapePath(shape: StudioShape, base: IconStyle, sizePx: Int, seed: Int, renderer: IconRenderer): Path {
        val s = sizePx.toFloat()
        return when (shape) {
            StudioShape.INHERIT -> {
                // The distro's ORIGINAL treatment means "no mask"; a style still
                // needs a plate, so it falls back to the default rounded square.
                if (base.treatment == IconTreatment.ORIGINAL) {
                    renderer.maskPath(base.copy(treatment = IconTreatment.ROUNDED_SQUARE), sizePx)
                } else {
                    renderer.maskPath(base, sizePx)
                }
            }
            StudioShape.SQUARE -> Path().apply { addRect(0f, 0f, s, s, Path.Direction.CW) }
            StudioShape.PILL -> Path().apply {
                val w = s * 0.72f
                val l = (s - w) / 2f
                addRoundRect(RectF(l, 0f, l + w, s), w / 2f, w / 2f, Path.Direction.CW)
            }
            StudioShape.BLOB -> blob(s, seed)
        }
    }

    /** A soft, slightly lopsided round, different per app but stable per app. */
    private fun blob(s: Float, seed: Int): Path {
        val c = s / 2f
        val r = FloatArray(4) { i -> s * (0.46f + (((seed ushr (i * 3)) and 7) - 3.5f) / 120f) }
        val k = 0.5523f
        return Path().apply {
            moveTo(c, c - r[0])
            cubicTo(c + r[0] * k, c - r[0], c + r[1], c - r[1] * k, c + r[1], c)
            cubicTo(c + r[1], c + r[2] * k, c + r[2] * k, c + r[2], c, c + r[2])
            cubicTo(c - r[2] * k, c + r[2], c - r[3], c + r[3] * k, c - r[3], c)
            cubicTo(c - r[3], c - r[0] * k, c - r[0] * k, c - r[0], c, c - r[0])
            close()
        }
    }

    private fun scaled(path: Path, k: Float, c: Float): Path =
        Path(path).apply { transform(Matrix().apply { setScale(k, k, c, c) }) }

    private fun offset(path: Path, d: Float): Path = Path(path).apply { offset(d, d) }

    private fun resolve(color: StudioColor, app: Int, accent: Int): Int = when (color) {
        is FixedColor -> color.argb
        is StudioInk -> resolveInk(color, app, accent)
    }

    private fun resolveInk(ink: StudioInk, app: Int, accent: Int): Int = when (ink) {
        StudioInk.WHITE -> Color.WHITE
        StudioInk.SOFT_WHITE -> 0xFFF2F2F4.toInt()
        StudioInk.NEAR_BLACK -> 0xFF161616.toInt()
        StudioInk.BLACK -> 0xFF07070B.toInt()
        StudioInk.SMOKE -> 0xFF0A0A0E.toInt()
        StudioInk.CHARCOAL -> 0xFF0B0B0E.toInt()
        StudioInk.PAPER -> 0xFFFFFDF4.toInt()
        StudioInk.CLAY_GREY -> 0xFFE6E4EC.toInt()
        StudioInk.TERMINAL -> 0xFF031A08.toInt()
        StudioInk.PHOSPHOR -> 0xFF39FF7A.toInt()
        StudioInk.APP -> app
        StudioInk.APP_LIGHT -> blend(app, Color.WHITE, 0.25f)
        StudioInk.APP_DARK -> blend(app, Color.BLACK, 0.4f)
        StudioInk.APP_PASTEL -> blend(app, Color.WHITE, 0.62f)
        StudioInk.APP_SHIFT -> hueShift(app)
        StudioInk.ACCENT_LIGHT -> blend(accent, Color.WHITE, 0.58f)
        StudioInk.ACCENT_DARK -> blend(accent, Color.BLACK, 0.55f)
    }

    private fun withAlpha(color: Int, alpha: Float): Int =
        if (alpha >= 1f) color else Color.argb((255 * alpha).toInt(), Color.red(color), Color.green(color), Color.blue(color))

    private fun blend(a: Int, b: Int, t: Float): Int = Color.rgb(
        (Color.red(a) + (Color.red(b) - Color.red(a)) * t).toInt(),
        (Color.green(a) + (Color.green(b) - Color.green(a)) * t).toInt(),
        (Color.blue(a) + (Color.blue(b) - Color.blue(a)) * t).toInt(),
    )

    /** The gradient's far end: the same colour turned ~40 degrees and lifted. */
    private fun hueShift(color: Int): Int {
        val hsv = FloatArray(3)
        Color.colorToHSV(color, hsv)
        hsv[0] = (hsv[0] + 40f) % 360f
        hsv[1] = maxOf(hsv[1], 0.55f)
        hsv[2] = minOf(1f, hsv[2] + 0.12f)
        return Color.HSVToColor(hsv)
    }

}

/** What a tier hands the studio to draw. */
sealed class StudioGlyph {
    /** Pack paths in viewBox units: line, bold or brand glyphs. */
    class Paths(
        val paths: List<Path>,
        val viewBox: Float,
        val stroked: Boolean,
        val strokeWidth: Float,
    ) : StudioGlyph()

    /** The app's own art (monochrome layer, else foreground), as a shape. */
    class Silhouette(val drawable: Drawable) : StudioGlyph()

    /** An old non-adaptive icon: drawn in its own colours on the plate. */
    class Artwork(val drawable: Drawable) : StudioGlyph()
}

enum class PlateKind { NONE, SOLID, GRADIENT }

enum class StudioShape { INHERIT, SQUARE, PILL, BLOB }

/**
 * A colour in a recipe: one of the named [StudioInk]s, resolved per icon, or a
 * [FixedColor] a drop brings with it. Sealed so [StudioRenderer.resolve] is
 * exhaustive and the launch styles keep naming inks unchanged.
 */
sealed interface StudioColor

/** An exact colour from a drop recipe, opaque ARGB. */
data class FixedColor(val argb: Int) : StudioColor

/** Colours a recipe names. App and accent ones are resolved per icon. */
enum class StudioInk : StudioColor {
    WHITE, SOFT_WHITE, NEAR_BLACK, BLACK, SMOKE, CHARCOAL, PAPER, CLAY_GREY,
    TERMINAL, PHOSPHOR, APP, APP_LIGHT, APP_DARK, APP_PASTEL, APP_SHIFT,
    ACCENT_LIGHT, ACCENT_DARK,
}

/** One style, as numbers. Defaults are "off", so a recipe names only its moves. */
data class StudioRecipe(
    val id: String,
    val plateKind: PlateKind = PlateKind.SOLID,
    val plate: StudioColor = StudioInk.APP,
    val plateEnd: StudioColor? = null,
    val plateAlpha: Float = 1f,
    val ink: StudioColor = StudioInk.WHITE,
    val shape: StudioShape = StudioShape.INHERIT,
    val rim: Float = 0f,
    val gloss: Float = 0f,
    val innerShade: Float = 0f,
    val emboss: Boolean = false,
    val bevel: Boolean = false,
    val neon: Boolean = false,
    val glow: Float = 0f,
    val glyphShadow: Boolean = false,
    val scanlines: Boolean = false,
    val pixelGrid: Int = 0,
    val border: Float = 0f,
    val dropShadow: Float = 0f,
    val tilt: Float = 0f,
    val inset: Float = 1f,
    val outline: StudioColor? = null,
    val outlineWidth: Float = 0f,
    val strokeScale: Float = 1f,
)

/**
 * The launch styles. Ids are stored in prefs and sent over the bridge, so they
 * are append-only: renaming one drops every icon wearing it back to the
 * distro's own. Which ones are free is decided in Dart, beside billing.
 */
object StudioStyles {
    private val all = listOf(
        StudioRecipe("glassLite", plate = StudioInk.WHITE, plateAlpha = 0.22f),
        StudioRecipe("glass", plate = StudioInk.WHITE, plateAlpha = 0.16f, rim = 0.75f, gloss = 0.22f),
        StudioRecipe("clear", plate = StudioInk.WHITE, plateAlpha = 0.05f, rim = 0.95f),
        StudioRecipe("tinted", plateAlpha = 0.5f, rim = 0.55f),
        StudioRecipe("dark", plate = StudioInk.SMOKE, plateAlpha = 0.62f, rim = 0.16f, ink = StudioInk.APP_LIGHT),
        StudioRecipe("clay", innerShade = 0.32f, dropShadow = 0.3f, inset = 0.9f, strokeScale = 1.25f),
        StudioRecipe("emboss", plate = StudioInk.CLAY_GREY, ink = StudioInk.APP_DARK, emboss = true, inset = 0.86f),
        StudioRecipe("glossy", gloss = 0.55f),
        StudioRecipe("neon", plate = StudioInk.BLACK, ink = StudioInk.APP_LIGHT, neon = true, glow = 0.08f),
        StudioRecipe("grad", plateKind = PlateKind.GRADIENT, plateEnd = StudioInk.APP_SHIFT),
        StudioRecipe("pastel", plate = StudioInk.APP_PASTEL, ink = StudioInk.APP_DARK),
        StudioRecipe("you", plate = StudioInk.ACCENT_LIGHT, ink = StudioInk.ACCENT_DARK),
        StudioRecipe("mono", plate = StudioInk.WHITE, ink = StudioInk.NEAR_BLACK),
        StudioRecipe("amoled", plateKind = PlateKind.NONE, strokeScale = 1.15f),
        StudioRecipe("shadow", plate = StudioInk.CHARCOAL, ink = StudioInk.SOFT_WHITE, glyphShadow = true),
        StudioRecipe("pill", shape = StudioShape.PILL),
        StudioRecipe("pixel", shape = StudioShape.SQUARE, bevel = true, pixelGrid = 20, strokeScale = 1.4f),
        StudioRecipe(
            "terminal", plate = StudioInk.TERMINAL, ink = StudioInk.PHOSPHOR, scanlines = true,
            glow = 0.025f, outline = StudioInk.PHOSPHOR, outlineWidth = 0.015f,
        ),
        StudioRecipe("sticker", border = 0.07f, dropShadow = 0.32f, tilt = 4f, inset = 0.86f),
        StudioRecipe(
            "doodle", shape = StudioShape.BLOB, plate = StudioInk.PAPER, ink = StudioInk.NEAR_BLACK,
            outline = StudioInk.NEAR_BLACK, outlineWidth = 0.035f, tilt = 2f, inset = 0.9f, strokeScale = 1.2f,
        ),
    ).associateBy { it.id }

    /** Ids of the launch styles. A drop may never reuse one. */
    val builtInIds: Set<String> get() = all.keys

    /**
     * The recipe for [id], or null for none or an id this build does not know.
     * Launch styles first, then the drops this phone has verified, so a drop
     * can never shadow a launch style.
     */
    fun byId(id: String?): StudioRecipe? = id?.let { all[it] ?: StudioDrops.recipe(it) }
}
