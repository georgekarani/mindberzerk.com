package com.mindhunter.g_launcher.icons

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.drawable.BitmapDrawable
import android.os.Process
import android.util.LruCache
import com.mindhunter.g_launcher.apps.AppRepository
import com.mindhunter.g_launcher.apps.ComponentKey
import com.mindhunter.g_launcher.cdn.PackChangeNotifier
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.locks.ReentrantReadWriteLock
import kotlin.concurrent.read
import kotlin.concurrent.write

/**
 * The slice that decides whether the drawer scrolls.
 *
 * Three layers, fastest first:
 *   1. memory LRU  — microseconds. Nearly every hit during a fling lands here.
 *   2. disk        — ~1ms. Survives process death, which is the whole point:
 *                    a launcher gets killed constantly, and re-rendering 200
 *                    icons on every cold start would be a visible stall.
 *   3. render      — 2-5ms per icon. On a 40-icon screen that is several
 *                    dropped frames if it ever happens on the main thread.
 *                    So it never does.
 *
 * Cache key is (componentKey, updateToken, themeId, sizePx):
 *   - updateToken changes when the app updates -> new icon, new key.
 *   - themeId changes when the user switches theme.
 *   - sizePx because home grid and drawer ask for different sizes, and scaling
 *     a 96px bitmap up to 144px looks exactly as bad as it sounds.
 */
class IconCache(
    context: Context,
    private val repository: AppRepository,
    private val extractor: IconExtractor,
    private val renderer: IconRenderer,
    private val heroes: HeroIconResolver,
    private val brands: BrandIconResolver,
) {

    private companion object {
        /** The values [setOverrides] understands. Mirrored in Dart's app_identity.dart. */
        const val OVERRIDE_APP = "app"
        const val OVERRIDE_PACK = "pack:"
        const val OVERRIDE_IMAGE = "image:"

        /**
         * ~1/8 of the heap, the conventional Android split. A 144px ARGB_8888
         * icon is ~83KB raw, but we cache PNG bytes (~8-15KB), so this holds
         * several hundred — more than any drawer shows at once.
         */
        val MEMORY_BUDGET_BYTES: Int = (Runtime.getRuntime().maxMemory() / 8).toInt()

        /** Sizes a warm pass covers: drawer, home grid and dock in practice. */
        const val WARM_SIZES = 3
    }

    // Held because the picker queries the package manager on demand, long after
    // construction. The constructor parameter is not a property, so a method
    // cannot reach it.
    private val appContext = context.applicationContext

    private val diskDir = File(appContext.cacheDir, "icons").apply { mkdirs() }

    /**
     * Third-party icon packs (Icon Pack Studio, Nova-format packs from Play).
     *
     * CONSTRUCTED HERE rather than injected, unlike the other four collaborators,
     * and that is deliberate. Those are passed in because they are shared: the
     * extractor and renderer are used by more than one caller. This one has
     * exactly one consumer, so injecting it would mean editing whoever builds
     * the cache to hand over an object only the cache ever touches.
     */
    private val iconPacks = IconPackResolver(appContext)

    /**
     * Two threads, not one: a fling can request 20 icons at once and a single
     * worker serialises them into a visible cascade. Not more than two — icon
     * rendering is allocation-heavy and more threads just means more GC.
     */
    private val io = Executors.newFixedThreadPool(2)

    /**
     * One background-priority thread that renders EVERY app after a style or
     * pack switch, so the drawer is ready before the user pages to it.
     *
     * Without it a switch only re-rendered what was on screen, and each page
     * changed over only when visited: the "icon pack takes ages to apply" the
     * user saw. On-demand requests still go to [io] and are not queued behind
     * this; the two meet at the disk tier, whose temp-and-rename write makes a
     * duplicate render harmless.
     */
    private val warm = Executors.newSingleThreadExecutor { task ->
        Thread({
            Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND)
            task.run()
        }, "g_launcher-icon-warm")
    }

    /** Bumped per switch; a running warm pass stops once it is stale. */
    private val warmGeneration = AtomicInteger()

    /**
     * How often each pixel size has been asked for. A warm pass renders the
     * busiest sizes first (the drawer and home grid) and skips the rare ones
     * (setup and settings previews), which render on demand as before.
     */
    private val sizeHits = ConcurrentHashMap<Int, Int>()

    /**
     * Renders READ, switches WRITE.
     *
     * ─── WHY, NOW THAT A SWITCH IS OFF THE MAIN THREAD ───────────────────────
     *
     * [setTheme] flips [themeId] and [style] and then loads the new packs, and
     * renders run on [io]. A render landing between the flip and the end of
     * the load computed the NEW cache key and drew with the OLD pack, then
     * wrote that bitmap to disk, where it stayed wrong for that app until the
     * cache was cleared. The window was always there; moving the switch onto
     * a background lane (the ANR and distro-freeze fix) made it seconds long
     * on a budget phone. Holding renders back for the length of a switch closes
     * it, and costs nothing the rest of the time: reads do not block reads.
     */
    private val switchLock = ReentrantReadWriteLock()

    private val memory = object : LruCache<String, ByteArray>(MEMORY_BUDGET_BYTES) {
        override fun sizeOf(key: String, value: ByteArray): Int = value.size
    }

    init {
        // PHASE C2 — the hot-swap. The cache registers ITSELF rather than being
        // wired up by whoever constructs it, because the cache is the thing that
        // knows it must invalidate, and a registration living in
        // LauncherApplication is a line someone deletes during a refactor
        // without any test noticing.
        //
        // Fires on a WorkManager thread. Everything it touches is either
        // @Synchronized or thread-safe, and the disk sweep goes onto [io].
        PackChangeNotifier.register { _, packId -> onPackChanged(packId) }
    }

    @Volatile
    private var themeId: String = "default"

    @Volatile
    private var style: IconStyle = IconStyle(treatment = IconTreatment.ROUNDED_SQUARE)

    /**
     * The user's chosen third-party icon pack, by package name. Null = none.
     *
     * DELIBERATELY NOT A FIELD ON [IconStyle], and the reason is worth stating
     * because putting it there is the obvious move. IconStyle is THEME CONTENT:
     * it arrives from a theme.json over the CDN, and adding a field to it means
     * the eight-place ritual plus a Pigeon wire change. But a third-party pack
     * is not content a distro can author — it names an APK that happens to be
     * installed on ONE device. A theme could not fill it in even if it wanted
     * to, so it does not belong in the theme's payload.
     *
     * It is a device-level choice, so it lives beside the style rather than
     * inside it, and reaches the cache key on its own.
     */
    @Volatile
    private var systemIconPack: String? = null

    /**
     * Single-app icon choices, by component key. PHASE G2b. See
     * [setOverrides] for the values and [renderOverride] for how each draws.
     */
    @Volatile
    private var overrides: Map<String, String> = emptyMap()

    /**
     * A resolver per pack that some override names, loaded once. Separate
     * from [iconPacks], which is the ONE pack chosen for every app: one app
     * borrowing a drawing from another pack must not swap the whole drawer.
     */
    private val overridePacks = HashMap<String, IconPackResolver>()

    /**
     * Memory is dropped; disk is NOT. Switching back to a theme you have used
     * before then costs a disk read rather than 200 re-renders.
     *
     * THE EARLY RETURN IS LOAD-BEARING, NOT AN OPTIMISATION.
     *
     * Dart's `effectiveThemeProvider` watches `prefsProvider`, and calls this on
     * every emit. So this method fires on EVERY prefs write — hiding an app,
     * moving the dock, toggling verbose boot, nudging drawer columns, creating a
     * folder. None of those touch the icons, and `iconCacheId` comes back
     * byte-identical, but without this guard `evictAll()` still runs and the
     * whole memory tier is thrown away. The user then flings the drawer and every
     * icon re-reads from disk (~1ms each) for no reason at all.
     *
     * IconStyle is a data class, so this comparison is structural and free.
     * Do not "simplify" it away.
     */
    fun setTheme(themeId: String, style: IconStyle) = switchLock.write {
        if (themeId == this.themeId && style == this.style) return@write

        this.themeId = themeId
        this.style = style
        heroes.load(style.heroPack)
        brands.load(style.brandPack)
        memory.evictAll()
        prewarm()
    }

    /**
     * Select a third-party icon pack, or null to stop using one.
     *
     * The same early return as [setTheme], for the same reason: this will be
     * called on every settings emit once it is wired to prefs, and dropping the
     * memory tier because the user moved the dock is exactly the bug the guard
     * above documents.
     *
     * DISK IS NOT SWEPT, and does not need to be. The pack name is part of
     * [cacheKey], so entries rendered under a different pack simply are not
     * looked up. Switching back to a pack you used before is then a disk read
     * rather than a re-render, which is the same property switching themes has.
     */
    fun setSystemIconPack(packageName: String?) {
        if (packageName == systemIconPack) return

        // LOAD BEFORE FLIPPING THE FIELD. The order is the whole correctness of
        // this method and it is not the order you write first.
        //
        // `systemIconPack` is part of [cacheKey], and `get` runs on a DIFFERENT
        // thread pool from this call. Flip the field first and there is a window
        // where a concurrent icon request computes the NEW cache key while
        // `iconPacks` still holds the OLD pack — it renders without the new
        // artwork and writes that bitmap to disk under the new key. The icon is
        // then permanently wrong for that app, and only for whichever apps
        // happened to be on screen at the moment of the switch, which is as
        // close to unreproducible as this codebase gets.
        //
        // Loading first, under the switch lock, closes it. Renders hold the
        // read side and take their key again inside it, so none can start
        // between the load and the flip, and none can straddle them.
        // [IconPackResolver.resolve] no longer holds its own monitor, which
        // is what lets both icon threads decode pack drawables at once.
        switchLock.write {
            iconPacks.load(packageName)
            systemIconPack = packageName
            memory.evictAll()
        }
        prewarm()
    }

    /**
     * Replace the single-app choices. Same early return and the same
     * load-before-flip order as [setSystemIconPack], for the same reasons: this
     * is pushed on every prefs emit, and a request racing the flip must never
     * key a bitmap against a pack that is not loaded yet.
     */
    fun setOverrides(next: Map<String, String>) {
        if (next == overrides) return

        synchronized(overridePacks) {
            for (pkg in next.values.mapNotNull(::packOf).toSet()) {
                if (pkg !in overridePacks) {
                    overridePacks[pkg] = IconPackResolver(appContext).also { it.load(pkg) }
                }
            }
        }
        overrides = next
        // Every bitmap in memory was filed under the old choice for its app.
        // Disk needs nothing: the choice is in [cacheKey].
        memory.evictAll()
    }

    private fun packOf(choice: String): String? =
        if (choice.startsWith(OVERRIDE_PACK)) choice.removePrefix(OVERRIDE_PACK) else null

    /** Installed packs, for the picker. Queries the package manager; not hot. */
    fun installedIconPacks(): List<InstalledIconPack> = IconPackDiscovery.list(appContext)

    /**
     * A pack APK was installed, updated or removed. Re-read and drop derived
     * bitmaps.
     *
     * An UPDATE keeps the package name, so [IconPackResolver.load] would early-
     * return and keep serving drawables from a Resources handle opened against
     * the previous APK. Same trap as a CDN pack update, arriving through Play
     * instead. Wire this to a PACKAGE_REPLACED receiver when one exists.
     */
    fun onIconPackAppChanged() {
        // TWO EARLY RETURNS, both load-bearing, because the natural caller is
        // the launcher's app-change watcher and that fires for EVERY app on the
        // device. Play auto-updates a dozen at once; without these, an unrelated
        // overnight update would clear the icon disk cache a dozen times and
        // every icon on the phone would re-render in the morning.
        //
        //   1. nobody selected a pack, which is almost everyone: free.
        //   2. the selected pack's APK did not change: free, one binder call.
        //
        // Only a pack that genuinely changed reaches `clear()`.
        if (systemIconPack == null) return
        if (!iconPacks.reloadIfChanged()) return
        clear()
    }

    /** Callback fires on an IO thread. Marshal to main yourself. */
    fun get(componentKey: String, sizePx: Int, callback: (ByteArray?) -> Unit) {
        sizeHits.merge(sizePx, 1, Int::plus)

        // O(1) lookup: this runs on the main thread once per icon requested.
        val token = repository.updateToken(componentKey)

        val key = cacheKey(componentKey, token, sizePx)

        memory.get(key)?.let {
            callback(it)
            return
        }

        io.execute {
            // The key is taken again INSIDE the lock: a switch that finished
            // while this waited has changed it, and the bitmap must be filed
            // under the theme it was actually drawn with.
            var drawnKey = key
            val bytes = runCatching {
                switchLock.read {
                    drawnKey = cacheKey(componentKey, token, sizePx)
                    loadOrRender(componentKey, drawnKey, sizePx)
                }
            }.getOrNull()
            if (bytes != null) memory.put(drawnKey, bytes)
            callback(bytes)
        }
    }

    /**
     * Render a handful of apps in an ARBITRARY tint, for the storefront.
     *
     * ─── NOT THROUGH THE CACHE, AND THAT IS THE WHOLE POINT ───────────────────
     *
     * Every other path in this file goes through [get], which is keyed by
     * `style.fingerprint()` and writes to both tiers. A previewed tint must not
     * touch either: the key does not carry the previewed colour, so writing
     * Kali blue while the user is on Ubuntu would poison the drawer with a pack
     * nobody bought, and it would survive a restart because the disk tier does.
     *
     * So this renders straight to bytes and keeps nothing. It costs a render per
     * call, which is the correct trade for eight icons a user is looking at
     * while deciding whether to pay.
     *
     * ─── AND IT NEEDS NO PURCHASE, BY CONSTRUCTION ────────────────────────────
     *
     * The geometry is `arcticons-line`, already installed because it is free and
     * required by whichever pack the device already has. A derived pack is 207
     * bytes of colour. So a preview is installed geometry plus a hex value, and
     * asking Play for permission to show it would be asking about something the
     * device is already holding.
     *
     * [tint] is the pack's colour. The plate follows the same rule the real
     * renderer uses, `IconContrast.plateFor`, so what the user is shown is what
     * they would get rather than a flattering approximation.
     *
     * Returns one entry per requested package, null where nothing could be
     * drawn, so the caller can lay out a fixed grid without matching lengths.
     */
    fun preview(
        componentKeys: List<String>,
        tint: Int,
        sizePx: Int,
        callback: (List<ByteArray?>) -> Unit,
    ) {
        io.execute {
            val out = componentKeys.map { key ->
                runCatching { renderPreview(key, tint, sizePx) }.getOrNull()
            }
            callback(out)
        }
    }

    /**
     * The applied brand pack's drawing for [packageName], bare: no plate, no
     * mask, white on transparency. Null when the pack has no drawing for it,
     * no pack is loaded, or its paths will not parse.
     *
     * NOT CACHED here. It is one small bitmap per bar, asked for once per
     * theme, and Dart memoises it under the same style id that keys the grid,
     * so a pack change re-asks exactly when this answer could change.
     */
    fun glyph(
        packageName: String,
        sizePx: Int,
        callback: (ByteArray?) -> Unit,
    ) {
        io.execute {
            val bytes = runCatching {
                val glyph = brands.resolvePackage(packageName) ?: return@runCatching null
                val paths = brands.parsePaths(glyph)
                if (paths.isEmpty()) return@runCatching null
                val bitmap = renderer.renderGlyph(
                    paths,
                    brands.viewBox,
                    sizePx,
                    stroked = brands.stroked,
                    strokeWidth = brands.strokeWidth,
                )
                val out = bitmap.toPngBytes()
                bitmap.recycle()
                out
            }.getOrNull()
            callback(bytes)
        }
    }

    /**
     * The GENERATOR TIER ON ITS OWN: each app's own artwork, remasked into the
     * current style's shape, with no pack consulted at any level.
     *
     * The twin of [preview], and it exists for the same reason. [get] walks
     * four tiers and stops at the first that answers, so on a device holding a
     * brand pack it can never show what no pack would look like. Setup's icon
     * step has to draw both answers at once and only one style can be applied.
     *
     * Same [io] executor and the same "every failure is a null" contract, so a
     * key that cannot be extracted leaves a hole rather than taking the batch
     * down. Nothing is written to either cache tier: `cacheKey` is built from
     * the applied style, and these bitmaps deliberately are not it.
     */
    fun previewGenerated(
        componentKeys: List<String>,
        sizePx: Int,
        callback: (List<ByteArray?>) -> Unit,
    ) {
        io.execute {
            val out = componentKeys.map { key ->
                runCatching {
                    val bitmap = renderGenerated(key, sizePx) ?: return@runCatching null
                    val bytes = bitmap.toPngBytes()
                    bitmap.recycle()
                    bytes
                }.getOrNull()
            }
            callback(out)
        }
    }

    private fun renderPreview(componentKey: String, tint: Int, sizePx: Int): ByteArray? {
        val glyph = brands.resolve(componentKey) ?: return null
        val paths = brands.parsePaths(glyph)
        if (paths.isEmpty()) return null

        // The pack's own tint REPLACES whatever colour the installed pack
        // stamped, which is exactly what a derived pack does on the device. The
        // rest of the style is the user's: their shape, their corner radius,
        // their size. A preview in someone else's shape would be selling a
        // product that does not exist.
        val bitmap = renderer.renderBrand(
            glyph.copy(color = tint),
            paths,
            brands.viewBox,
            style,
            sizePx,
            stroked = brands.stroked,
            strokeWidth = brands.strokeWidth,
        )
        val bytes = bitmap.toPngBytes()
        bitmap.recycle()
        return bytes
    }

    /**
     * A verified pack just landed. Drop everything derived from the old one.
     *
     * THE DISK TIER IS THE SUBTLE HALF. The cache key includes
     * `style.fingerprint()`, which carries the pack ID but NOT the pack
     * VERSION — deliberately, because threading a version through IconStyle
     * would mean touching all eight of the places a field has to be added and
     * would change the Pigeon wire format for something no theme author ever
     * sets. The consequence is that after an update the disk key is unchanged,
     * so every icon rendered from the old pack keeps being served from disk,
     * forever, and a brand pack that just gained 3,400 glyphs looks exactly
     * like a download that never happened.
     *
     * Clearing disk here costs a one-off re-render of whatever is on screen,
     * at most once a day, on a job that already only runs on unmetered power.
     * That is the correct trade.
     *
     * Ignores the packId and clears everything. Being precise would mean
     * knowing which cached bitmaps came from which layer of the pipeline, and
     * that information is not kept anywhere — nor should it be, to save one
     * re-render a day.
     */
    fun onPackChanged(packId: String) = switchLock.write {
        // Both resolvers keep the id they were asked for, so an update, same
        // id with new bytes, needs reload(), not load(). load() would return
        // early. Under the switch lock for the reason [switchLock] gives.
        heroes.reload()
        brands.reload()
        clear()
    }

    fun clear() {
        memory.evictAll()
        io.execute { diskDir.listFiles()?.forEach { it.delete() } }
    }

    /**
     * Android is asking for memory back. Give up bitmaps, keep the disk.
     *
     * THE DISK TIER IS NOT TOUCHED AT ANY LEVEL, and that is the entire point
     * of having one. Every comment in this file about a launcher being killed
     * constantly was describing a real thing: `dumpsys activity exit-info`
     * showed six LOW_MEMORY kills in fourteen hours. Dropping disk here would
     * mean every one of those kills is followed by two hundred re-renders on
     * the next home press, which is the visible stall the disk tier exists to
     * prevent, arriving at exactly the worst moment.
     *
     * [full] false halves the tier instead of emptying it, for the level where
     * the launcher is still on screen. `trimToSize` evicts least-recently-used
     * first, so what survives is what the user is currently looking at.
     */
    fun trimMemory(full: Boolean) {
        if (full) memory.evictAll() else memory.trimToSize(MEMORY_BUDGET_BYTES / 2)
    }

    /**
     * Render every installed app, at every size the UI has used, in the
     * background. Disk hits are only read into memory, so a pass after a
     * no-op switch costs file reads, not renders. A newer switch stops it.
     */
    fun prewarm() {
        val generation = warmGeneration.incrementAndGet()
        val sizes = sizeHits.entries
            .sortedByDescending { it.value }
            .take(WARM_SIZES)
            .map { it.key }
        val keys = repository.cached().map { it.componentKey }
        if (sizes.isEmpty() || keys.isEmpty()) return

        warm.execute {
            val started = android.os.SystemClock.elapsedRealtime()
            for (sizePx in sizes) {
                for (componentKey in keys) {
                    if (warmGeneration.get() != generation) return@execute
                    val token = repository.updateToken(componentKey)
                    runCatching {
                        switchLock.read {
                            val key = cacheKey(componentKey, token, sizePx)
                            if (memory.get(key) == null) {
                                loadOrRender(componentKey, key, sizePx)
                                    ?.let { memory.put(key, it) }
                            }
                        }
                    }
                }
            }
            android.util.Log.i(
                "GLauncherIcons",
                "warm: ${keys.size} apps x ${sizes.size} sizes in " +
                    "${android.os.SystemClock.elapsedRealtime() - started} ms",
            )
        }
    }

    fun shutdown() {
        io.shutdown()
        warm.shutdown()
    }

    // ---- internals -------------------------------------------------------

    private fun loadOrRender(componentKey: String, key: String, sizePx: Int): ByteArray? {
        val file = File(diskDir, key)
        if (file.exists()) {
            return runCatching { file.readBytes() }.getOrNull()
        }

        // FOUR LAYERS, MOST SPECIFIC FIRST. Each miss is normal, not an error.
        //
        //   1. icon pack — a third-party pack the user installed and CHOSE.
        //   2. hero      — hand-drawn FOR this distro. "Yaru's Firefox."
        //   3. brand     — CC0 glyph, same under every theme. "Firefox."
        //   4. generator — re-masks the app's own icon. Always succeeds, so the
        //                  grid never has a hole in it.
        //
        // Hero above brand is the whole point of hero packs: when a distro has
        // bothered to draw an icon, that is the more specific answer than a
        // silhouette shared with every other theme.
        //
        // THE USER'S PACK SITS ABOVE ALL OF IT, because picking one is the most
        // explicit statement anyone makes about their icons. Everything below is
        // an inference — the distro's taste, a brand's identity, or a guess at
        // reshaping the app's own art. A person who went to Play, installed a
        // pack and selected it has said what they want.
        //
        // The layers below still fill the gaps, so a pack covering 300 apps does
        // not leave the other hundred bare. If that mixing ever reads as
        // incoherent, moving `renderIconPack` below `renderHero` is the one-line
        // change, and it is a taste call rather than a correctness one.
        // ── WEB APPS SHORT-CIRCUIT THE WHOLE CHAIN ────────────────────────
        //
        // Not a fifth layer at the top of the four: a BRANCH that replaces
        // them. Every layer below keys on the package name, and a web app's
        // package is the browser it was added from, so all four give the wrong
        // answer rather than no answer. The icon pack, hero pack and brand pack
        // each hand back the BROWSER's icon, identically, for every site the
        // user has added; the generator returns null because IconExtractor
        // looks for an activity called `@web:...` and finds none.
        //
        // Wrong-and-confident is worse than absent, and here it was both at
        // once: blank tiles on a distro with no Chrome art, four identical
        // Chrome tiles on one that has it.
        //
        // A distro can still override a site's icon: `renderWebApp` falls
        // through to the normal chain when the system has no bitmap for it.
        // ── THE PERSON'S OWN CHOICE FOR THIS ONE APP COMES FIRST (G2b) ─────
        //
        // Above the web-app branch and the four layers, because it is the most
        // specific statement there is: not "these icons", but "this icon, for
        // this app". A choice that cannot draw (a pack since uninstalled, a
        // photo since deleted) falls through to the normal chain rather than
        // leaving a hole.
        val bitmap = renderOverride(componentKey, sizePx)
            ?: renderChain(componentKey, sizePx)?.let(::applyTint)
            ?: return null

        val bytes = bitmap.toPngBytes()
        bitmap.recycle()

        // Write to a temp file and rename: two threads can race on the same
        // icon, and a half-written PNG in the cache is a corrupt icon forever.
        runCatching {
            val tmp = File(diskDir, "$key.tmp")
            tmp.writeBytes(bytes)
            tmp.renameTo(file)
        }

        return bytes
    }

    /**
     * A drawable straight out of the user's chosen pack.
     *
     * Rendered through [IconRenderer.renderHero] with `applyMask = false`,
     * because that is precisely what this art is: final, already-shaped
     * artwork with its own silhouette and transparency. Masking it would slice
     * the corners off a shape the pack's author chose. The two cases are the
     * same case, so they share the code rather than growing a near-duplicate.
     */
    private fun renderIconPack(componentKey: String, sizePx: Int): Bitmap? {
        val drawable = iconPacks.resolve(componentKey) ?: return null
        return renderer.renderHero(drawable, style, sizePx, false)
    }

    /**
     * [sizePx] goes to the RESOLVER as well as the renderer, and that second
     * use is the whole of the Play "bitmap image optimization" fix.
     *
     * The resolver decodes the pack's PNG; the renderer then draws it into a
     * `sizePx` tile. Before, those two knew different things: the decode ran at
     * the source's own resolution and the renderer scaled it down, so the extra
     * pixels were allocated and immediately discarded.
     *
     * NOTHING WAS ADDED TO [cacheKey] FOR THIS, and it is worth saying why,
     * because a decode that varies with size is normally exactly the shape of a
     * stale-bitmap bug. `sizePx` has been in the key since this file was
     * written, for the unrelated reason that home and drawer ask at different
     * sizes. A 96px request and a 144px request were already separate entries,
     * so they stay separate now that they decode differently. Adding an
     * `IconStyle` field here would have been the wrong instinct: nothing about
     * this is theme content.
     */
    private fun renderHero(componentKey: String, sizePx: Int): Bitmap? {
        val hero = heroes.resolve(componentKey, sizePx) ?: return null
        return renderer.renderHero(hero, style, sizePx, heroes.packWantsMask())
    }

    /**
     * A brand glyph, if the pack has one AND its path parses. Malformed path
     * data from a CDN pack falls through to the generator rather than throwing —
     * a bad glyph should cost one app its brand icon, not take out the drawer.
     */
    private fun renderBrand(componentKey: String, sizePx: Int): Bitmap? {
        val glyph = brands.resolve(componentKey) ?: return null
        val paths = brands.parsePaths(glyph)
        // A glyph whose every path failed to parse falls through to the layer
        // below rather than drawing an empty tile. One malformed drawing in a
        // CDN pack must cost its own icon, never the drawer.
        if (paths.isEmpty()) return null
        return renderer.renderBrand(
            glyph,
            paths,
            brands.viewBox,
            style,
            sizePx,
            stroked = brands.stroked,
            strokeWidth = brands.strokeWidth,
        )
    }

    /**
     * A drawing for what KIND of app this is, when nothing knows which app.
     *
     * Three ways to return null, and all three are the same decision: say
     * nothing and let the generator answer.
     *
     *   - the index has not been built yet, on the very first frames
     *   - the loaded pack predates L4 and ships no `categories`
     *   - the drawing is there and its path data will not parse
     *
     * ─── AND THE CACHE KEY NEEDS NOTHING NEW ────────────────────────────────
     *
     * `fingerprint()` already carries `brandPack`, and the category glyphs live
     * inside that pack, so a pack change invalidates this tier along with the
     * brand tier it sits under. This is the one place the eight-place IconStyle
     * checklist would normally bite, and it does not bite because the tier
     * added no style.
     *
     * The one thing the key does NOT cover is an app changing its bucket
     * because its LABEL changed on update. That is a rename, the app-change
     * watcher already reacts to it, and the worst case in between is one app
     * wearing the previous bucket's drawing until the next reload.
     */
    private fun renderCategory(componentKey: String, sizePx: Int): Bitmap? {
        val pkg = ComponentKey.parse(componentKey)?.packageName ?: return null
        val bucket = CategoryIndex.bucketFor(pkg) ?: return null
        val glyph = brands.resolveCategory(bucket.key) ?: return null
        val paths = brands.parsePaths(glyph)
        if (paths.isEmpty()) return null
        return renderer.renderBrand(
            glyph,
            paths,
            brands.viewBox,
            style,
            sizePx,
            stroked = brands.stroked,
            strokeWidth = brands.strokeWidth,
        )
    }

    /**
     * A web app's own icon, drawn through the distro's shape.
     *
     * ─── THROUGH renderHero, AND WHY THAT IS THE RIGHT DOOR ─────────────────
     *
     * `renderHero` is the path for a finished drawable that already has its own
     * artwork, which is exactly what the system hands back for a shortcut. The
     * generator's door is the wrong one: it wants an `ExtractedIcon` with
     * separate foreground and background layers, and a shortcut bitmap has no
     * such layers to pull apart.
     *
     * ─── applyMask = true, AND IT IS A TRADE ────────────────────────────────
     *
     * Masking makes a web app take the distro's silhouette, which is the whole
     * of the decision to treat these as apps: a squircle drawer with four bare
     * squares in it does not read as one grid.
     *
     * The cost is real and worth writing down. Chrome composes its shortcut
     * icons as a circular favicon with a small browser badge already burned in,
     * so masking that to a squircle puts a circle inside a rounded square and
     * the result sits visibly smaller than its neighbours. If that reads badly
     * on device, `false` here is the one-line change, and it is a taste call
     * rather than a correctness one — the same wording `renderIconPack` uses
     * about its own ordering.
     *
     * ─── NULL FALLS THROUGH, IT DOES NOT DRAW A HOLE ────────────────────────
     *
     * A denied query, a revoked shortcut or an uninstalled browser all return
     * null here and the caller continues down the normal chain. That chain
     * answers with the BROWSER's icon, which is wrong but at least not blank,
     * and it is the same wrong icon this branch exists to avoid. It is the
     * lesser failure, not a good one.
     *
     * ─── AND A DISTRO CANNOT OVERRIDE THIS ──────────────────────────────────
     *
     * Because this runs first, a hero or brand pack can never claim a web app,
     * even one that named the exact component key. That is the price of the
     * branch and it is the right way round: the packs key on package name, so
     * letting them go first is what produced four Chrome tiles. If a distro
     * ever needs to art-direct a specific site, the fix is a hero lookup by
     * FULL component key ahead of this call, never reordering these two.
     *
     * ─── THE CACHE KEY CANNOT SEE A CHANGED FAVICON ─────────────────────────
     *
     * `cacheKey` mixes in `updateToken`, which for a web app is the label hash
     * (see `ShortcutRepository.entries`). A site that changes its icon without
     * changing its name therefore keeps the old bitmap indefinitely. Hashing
     * the drawable instead would mean loading it on every enumeration, which is
     * a binder call per web app on every package change, to catch something
     * that happens rarely. Settings > Rebuild icon cache already clears it, and
     * that is the documented escape hatch rather than an oversight.
     */
    private fun renderWebApp(componentKey: String, sizePx: Int): Bitmap? {
        if (!repository.shortcuts.store.owns(componentKey)) return null
        val drawable = repository.shortcuts.iconDrawable(
            componentKey,
            appContext.resources.displayMetrics.densityDpi,
        ) ?: return null
        return renderer.renderHero(drawable, style, sizePx, true)
    }

    /**
     * The single-app choice, drawn, or null to let the normal chain answer.
     *
     *   app          the generator tier on its own: the app's own artwork
     *   pack:<pkg>   that pack's drawing, unmasked, as [renderIconPack] does
     *   image:<path> the photo, decoded near [sizePx] and masked into the
     *                theme's shape, so a photo reads as an icon of this distro
     */
    /**
     * The distro's own answer for an app, with no single-app choice: the web
     * app branch, then the four layers. Shared by [loadOrRender] and the edit
     * sheet's preview of "the distro's icon".
     */
    private fun renderChain(componentKey: String, sizePx: Int): Bitmap? =
        renderWebApp(componentKey, sizePx)
            ?: renderIconPack(componentKey, sizePx)
            ?: renderHero(componentKey, sizePx)
            // A Studio style replaces the three tiers below with one look, but
            // keeps their glyphs. Hero and Play packs stay above it: they are
            // finished art the person chose, and applying a style clears them.
            ?: StudioStyles.byId(style.studioStyle)?.let { renderStudio(componentKey, sizePx, it, style) }
            ?: renderBrand(componentKey, sizePx)
            // PHASE L4. Below every layer that identifies the APP, above the
            // one that identifies nothing. See CategoryIndex.
            ?: renderCategory(componentKey, sizePx)
            ?: renderGenerated(componentKey, sizePx)

    /**
     * PHASE 9. [componentKey] as [choice] would draw it, before it is saved.
     * '' is the distro's own icon. A choice that cannot draw falls back to the
     * distro's, the same fall-through a saved choice gets, so the preview never
     * shows something the drawer would not.
     *
     * NOT CACHED: the cache is keyed by the SAVED choice, so an unsaved one
     * written there would be served after the sheet was cancelled.
     */
    fun previewChoice(
        componentKey: String,
        choice: String,
        sizePx: Int,
        callback: (ByteArray?) -> Unit,
    ) {
        io.execute {
            val bytes = runCatching {
                switchLock.read {
                    val bitmap = (if (choice.isEmpty()) null else renderOverride(componentKey, sizePx, choice))
                        ?: renderChain(componentKey, sizePx)?.let(::applyTint)
                        ?: return@read null
                    bitmap.toPngBytes().also { bitmap.recycle() }
                }
            }.getOrNull()
            callback(bytes)
        }
    }

    /**
     * PHASE 9. The person's icon tint over an icon the distro chose. A
     * single-app choice is never passed here: it is already what they asked
     * for, and tinting a photo they picked would undo the point of picking it.
     */
    private fun applyTint(bitmap: Bitmap): Bitmap {
        // A Studio style is a colour design of its own (Neon's glow, Pastel's
        // plates), and recolouring it in one tint would turn every style into
        // the same flat shade. The tint returns when the style is removed.
        if (StudioStyles.byId(style.studioStyle) != null) return bitmap
        val tint = style.iconTint ?: return bitmap
        val out = renderer.tinted(bitmap, tint)
        bitmap.recycle()
        return out
    }

    private fun renderOverride(
        componentKey: String,
        sizePx: Int,
        choice: String? = overrides[componentKey],
    ): Bitmap? {
        if (choice == null) return null
        return when {
            choice == OVERRIDE_APP -> renderGenerated(componentKey, sizePx)
            choice.startsWith(OVERRIDE_PACK) -> {
                // A pack the saved choices never named is loaded on demand: the
                // preview can name any installed pack.
                val pkg = choice.removePrefix(OVERRIDE_PACK)
                val resolver = synchronized(overridePacks) {
                    overridePacks.getOrPut(pkg) {
                        IconPackResolver(appContext).also { it.load(pkg) }
                    }
                }
                val drawable = resolver.resolve(componentKey) ?: return null
                renderer.renderHero(drawable, style, sizePx, false)
            }
            choice.startsWith(OVERRIDE_IMAGE) -> {
                val bitmap = decodeNear(File(choice.removePrefix(OVERRIDE_IMAGE)), sizePx)
                    ?: return null
                renderer.renderHero(BitmapDrawable(appContext.resources, bitmap), style, sizePx, true)
            }
            else -> null
        }
    }

    /**
     * Decode [file] at the smallest power-of-two sample that still covers
     * [sizePx], so a 12 MP photo costs an icon's worth of memory, not a
     * screen's. Null when the file is gone or is not an image.
     */
    private fun decodeNear(file: File, sizePx: Int): Bitmap? {
        if (!file.isFile) return null
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.path, bounds)
        val shorter = minOf(bounds.outWidth, bounds.outHeight)
        if (shorter <= 0) return null
        var sample = 1
        while (shorter / (sample * 2) >= sizePx) sample *= 2
        return BitmapFactory.decodeFile(
            file.path,
            BitmapFactory.Options().apply { inSampleSize = sample },
        )
    }

    /**
     * [componentKey] in a Studio style. The glyph comes from the same tiers the
     * plain chain would use (brand paths, then category paths, then the app's
     * own art), so a style changes how icons look and never which app an icon
     * says it is.
     */
    private fun renderStudio(
        componentKey: String,
        sizePx: Int,
        recipe: StudioRecipe,
        base: IconStyle,
    ): Bitmap? {
        val icon = runCatching { extractor.extract(componentKey) }.getOrNull()
        val glyph = studioPaths(componentKey)
            ?: icon?.let {
                if (it.isAdaptive) {
                    (it.monochrome ?: it.foreground)?.let { d -> StudioGlyph.Silhouette(d) }
                } else {
                    it.foreground?.let { d -> StudioGlyph.Artwork(d) }
                }
            }
            ?: return null
        val fallback = base.studioAccent ?: Color.GRAY
        return StudioRenderer.render(
            recipe = recipe,
            glyph = glyph,
            base = base,
            appColor = StudioRenderer.appColorOf(icon, fallback),
            accent = fallback,
            sizePx = sizePx,
            seed = componentKey.hashCode(),
            renderer = renderer,
        )
    }

    /** The brand pack's drawing for the app, else for its kind of app. */
    private fun studioPaths(componentKey: String): StudioGlyph? {
        val glyph = brands.resolve(componentKey)
            ?: ComponentKey.parse(componentKey)?.packageName
                ?.let { CategoryIndex.bucketFor(it) }
                ?.let { brands.resolveCategory(it.key) }
            ?: return null
        val paths = brands.parsePaths(glyph)
        if (paths.isEmpty()) return null
        return StudioGlyph.Paths(paths, brands.viewBox, brands.stroked, brands.strokeWidth)
    }

    /**
     * Several apps in [styleId], before it is applied: the store's swatches
     * and try-on strip. Uncached for the reason [previewGenerated] is: the
     * cache is keyed by the APPLIED style.
     */
    fun previewStudio(
        componentKeys: List<String>,
        styleId: String,
        sizePx: Int,
        callback: (List<ByteArray?>) -> Unit,
    ) {
        io.execute {
            val recipe = StudioStyles.byId(styleId)
            val out = componentKeys.map { key ->
                runCatching {
                    val bitmap = (if (recipe != null) renderStudio(key, sizePx, recipe, style) else null)
                        ?: return@runCatching null
                    val bytes = bitmap.toPngBytes()
                    bitmap.recycle()
                    bytes
                }.getOrNull()
            }
            callback(out)
        }
    }

    private fun renderGenerated(componentKey: String, sizePx: Int): Bitmap? {
        val icon = extractor.extract(componentKey) ?: return null
        return renderer.render(icon, style, sizePx)
    }

    private fun Bitmap.toPngBytes(): ByteArray {
        val out = java.io.ByteArrayOutputStream(16 * 1024)
        // PNG quality is ignored (lossless). WEBP would be smaller but costs
        // more CPU to decode, and we are optimising for scroll, not for disk.
        compress(Bitmap.CompressFormat.PNG, 100, out)
        return out.toByteArray()
    }

    private fun cacheKey(componentKey: String, token: Long, sizePx: Int): String {
        // systemIconPack is in the key for the same reason themeId is: change it
        // and every bitmap derived from the old one must stop being found.
        // Leaving it out would be the classic version of this bug — the setting
        // appears to work for apps nobody has scrolled past yet, and every app
        // already in the cache keeps its old icon forever.
        // The single-app choice is in the key for the same reason: changing it
        // must stop the old bitmap being found, and only for that one app.
        val raw = "$componentKey|$token|$themeId|$sizePx|${style.fingerprint()}" +
            "|${systemIconPack ?: "-"}|${overrides[componentKey] ?: "-"}"
        val digest = MessageDigest.getInstance("SHA-1").digest(raw.toByteArray())
        return digest.joinToString("") { "%02x".format(it) }
    }

    /**
     * Belt and braces: themeId SHOULD change whenever the style changes, but if
     * someone edits a CDN theme without bumping its id, this keeps stale icons
     * out of the cache instead of shipping a bug that only reproduces on
     * devices that happened to fetch the old theme first.
     */
    /**
     * NOTHING WAS ADDED HERE FOR THE LINE PACK, AND THAT IS THE POINT.
     *
     * A stroked brand pack is selected by `brandPack`, which is already in this
     * string, and coloured by `monochromeTint`, which is also already here. So
     * switching a distro from Kali blue to Mint green re-keys every cached
     * bitmap for free, with no new `IconStyle` field, no Pigeon regeneration
     * and none of the eight places a field has to be threaded through.
     *
     * The pack's own `style` and `strokeWidth` deliberately do NOT appear.
     * They are properties of the pack rather than of the theme, so they can
     * only change when the pack does, and a pack update already clears both
     * cache tiers through [onPackChanged].
     */
    private fun IconStyle.fingerprint(): String =
        "${treatment.name}:$cornerRadius:$foregroundScale:$backgroundColor:" +
            "$monochromeTint:$heroPack:$backgroundGradientEnd:$gradientAngle:" +
            "$brandPack:${brandTreatment.name}:tint3-$iconTint:" +
            "studio1-$studioStyle-$studioAccent-${StudioStyles.byId(studioStyle)?.hashCode() ?: 0}"
}
