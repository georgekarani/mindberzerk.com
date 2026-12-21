package com.mindhunter.g_launcher.system

import com.mindhunter.g_launcher.status.StatusOverlay
import android.app.Notification
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.util.LruCache
import java.io.ByteArrayOutputStream
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.os.Process
import android.os.UserHandle
import android.os.UserManager
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Notification badges: the count of live notifications per app, pushed to Dart.
 *
 * ─── WHY THIS IS NOT A PIGEON API ───────────────────────────────────────────
 *
 * Every other native surface in this app goes through Pigeon, and this one
 * deliberately does not.
 *
 * Pigeon generates one codec per schema and assigns ids to classes and enums by
 * their position in the file, so `launcher_api.dart` carries ids a shipped APK
 * already agrees on. Appending a method is safe; the danger is that a badge
 * feature naturally wants a "dot or count or none" enum, and adding a third
 * enum to that schema renumbers every existing class. `pack_api.dart` exists as
 * its own schema for exactly this reason, and its header says so at length.
 *
 * A plain MethodChannel needs no schema at all. It is also what the app already
 * does for the other thing the system pushes at it unprompted: `home_press` in
 * LauncherActivity is a BasicMessageChannel for the same reason.
 *
 * ─── WHAT THE USER HAS TO GRANT, AND WHY IT IS NOT A RUNTIME PERMISSION ─────
 *
 * Reading notifications is not a `requestPermissions` prompt. Android gates it
 * behind a full-page settings screen with a scary confirmation dialog, because
 * a notification listener can read the CONTENT of every notification on the
 * phone. There is no way to ask for less.
 *
 * For badges this service reads none of it. It counts, and it counts by
 * package. The one exception is the person's own choice: with notification
 * history turned on (PHASE 9, off by default) each post's title and text are
 * kept in this app's private files for seven days, on the phone only, and
 * turning it off deletes them. See [NotificationHistory].
 *
 * Until it is granted, `getActiveNotifications` is never called and Dart simply
 * receives no badges. Never a crash, never a nag, which is the same contract
 * the accessibility-gated gestures already live under.
 */
class NotificationBadgeService : NotificationListenerService() {

    /**
     * Connected means the user granted access AND the system has bound us.
     * Recomputing here is what makes a fresh grant show badges immediately
     * rather than on the next notification, which on a quiet phone could be
     * an hour and would read as the permission not having worked.
     */
    override fun onListenerConnected() {
        super.onListenerConnected()
        connected = true
        readHideSilentIcons()
        BadgeBridge.attachService(this)
        scheduleRecount(delayMs = 0L)
        // Just switched on from the guide: back to the launcher.
        PermissionGuide.onGranted(this, PermissionGuide.NOTIFICATIONS)
    }

    override fun onListenerDisconnected() {
        connected = false
        worker.removeCallbacks(recount)
        BadgeBridge.detachService(this)
        // Clear rather than leave the last counts on screen. Access was revoked
        // or the service was unbound, so every number we hold is now a claim we
        // cannot support.
        BadgeBridge.publish(emptyMap())
        super.onListenerDisconnected()
    }

    // ─── WHY POSTS ARE FILTERED AND COALESCED ──────────────────────────────
    //
    // Measured on the S22 (batterystats, 50 min): most of the launcher's CPU
    // was spent while another app was on screen, with the process held in the
    // foreground-service state by this very listener. A playing video or song
    // re-posts its ongoing notification every second or so, and each post ran
    // a full `getActiveNotifications`, which parcels every live notification
    // across the binder (large icons and pictures included), just to arrive
    // at the same counts.
    //
    // Ongoing notifications never count (see [countable]), so a post or
    // removal of one cannot change a badge: skipped outright. Everything else
    // is coalesced into one recount after a short quiet period, so a burst of
    // twelve group-chat messages costs one recount, not twelve. A badge
    // appearing 750 ms late is invisible; a recount per second is not.
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        // An ongoing one never moves a badge, but the status bar shows it
        // like Android does, so while the bar wants icons it still counts.
        if (sbn?.isOngoing == true && !statusIconsWanted()) return
        scheduleRecount()
        // PHASE 9. Kept only when the person turned history on; the check is
        // inside `record`, on the worker, so the binder thread never touches
        // the file.
        if (sbn != null) {
            val app = applicationContext
            worker.post { runCatching { NotificationHistory.record(app, sbn) } }
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        // Without this the bar kept counting a finished download, a stopped
        // song or an ended call: its removal never triggered a recount.
        if (sbn?.isOngoing == true && !statusIconsWanted()) return
        scheduleRecount()
    }

    override fun onNotificationRankingUpdate(rankingMap: NotificationListenerService.RankingMap?) {
        // Importance, silencing and Do not disturb change what the bar shows
        // without any post or removal.
        if (statusIconsWanted()) scheduleRecount()
    }

    private fun statusIconsWanted() = BadgeBridge.iconsWanted || StatusOverlay.wantsIcons

    // ─── WHY THE RECOUNT RUNS OFF THE MAIN THREAD ──────────────────────────
    //
    // Listener callbacks arrive on the main looper, and so did the recount.
    // `getActiveNotifications` parcels every live notification across the
    // binder, bitmaps included, and `getSerialNumberForUser` is another binder
    // call. On a busy phone that sat on the launcher's main thread during
    // startup, which Play reported as an input-dispatch ANR in this file.
    // Neither call needs the main thread; only the channel push does, and
    // BadgeBridge already posts that back.
    private val workerThread by lazy {
        HandlerThread("g_launcher-badges", Process.THREAD_PRIORITY_BACKGROUND).apply { start() }
    }
    private val worker by lazy { Handler(workerThread.looper) }
    private val recount = Runnable { publish() }

    /** True between connect and disconnect; read on the worker thread. */
    @Volatile
    private var connected = false

    private fun scheduleRecount(delayMs: Long = RECOUNT_DELAY_MS) {
        worker.removeCallbacks(recount)
        worker.postDelayed(recount, delayMs)
    }

    override fun onDestroy() {
        connected = false
        worker.removeCallbacks(recount)
        workerThread.quitSafely()
        super.onDestroy()
    }

    private companion object {
        const val RECOUNT_DELAY_MS = 750L
    }

    /**
     * Recount from scratch on every change rather than incrementing.
     *
     * Tempting to keep a running tally and adjust it, and wrong: posted and
     * removed callbacks can be missed while the service is unbound, an update
     * to an existing notification posts again with the same key, and a group
     * summary appears and disappears on its own schedule. A tally drifts, and a
     * badge that says three when there is one is worse than no badge.
     *
     * `getActiveNotifications` is a cheap binder call over a list that is
     * almost always short, and it is the only source that cannot be wrong.
     */
    private fun publish() {
        if (!connected) return
        val active = try {
            activeNotifications
        } catch (_: SecurityException) {
            // Racing a revoke. Not an error worth logging every time.
            return
        } ?: return

        val users = getSystemService(Context.USER_SERVICE) as? UserManager
        val counts = HashMap<String, Int>()
        // One binder call per profile, not one per notification.
        val serials = HashMap<UserHandle, Long>()

        for (sbn in active) {
            if (!countable(sbn)) continue

            // Keyed to match AppEntry exactly. A work-profile app is a
            // DIFFERENT entry in the drawer with the same package name, and
            // badging both from one count would put the work chat's unread
            // number on the personal one.
            val serial = serials.getOrPut(sbn.user) {
                users?.getSerialNumberForUser(sbn.user) ?: 0L
            }
            val key = "${sbn.packageName}#$serial"
            counts[key] = (counts[key] ?: 0) + 1
        }

        // A disconnect that landed mid-recount already cleared the badges;
        // publishing now would put back numbers we can no longer support.
        if (!connected) return
        BadgeBridge.publish(counts)
        if (BadgeBridge.iconsWanted || StatusOverlay.wantsIcons) publishIcons(active)
    }

    /** Recount now, for a caller that just started wanting status icons. */
    fun recountSoon() = scheduleRecount(delayMs = 0L)

    /**
     * The status bar's notification icons: newest app first, one per app, as
     * the white small icon Android itself draws, plus the app's accent colour.
     *
     * Only while the custom status bar wants them ([BadgeBridge.iconsWanted]),
     * and from the active list this recount already fetched, so turning the
     * feature on adds no binder calls. Icons are rendered once per app and
     * icon and kept in [BadgeBridge]'s cache.
     */
    private fun publishIcons(active: Array<StatusBarNotification>) {
        val shown = LinkedHashMap<String, StatusBarNotification>()
        val apps = HashSet<String>()
        val ranking = try {
            currentRanking
        } catch (_: SecurityException) {
            null
        }
        // TEMP-PROBE: what the bar counts, drawn on the bar in debug builds; remove after.
        BadgeBridge.probe = active.filter { inStatusBar(it, ranking) }.joinToString(" | ") { n ->
            val r = NotificationListenerService.Ranking()
            ranking?.getRanking(n.key, r)
            "${n.packageName} u${n.user.hashCode()} imp${r.importance} og${n.isOngoing} fl${n.notification?.flags} ch${n.notification?.channelId}"
        }
        for (sbn in active.filter { inStatusBar(it, ranking) }.sortedByDescending { it.postTime }) {
            apps.add(sbn.packageName)
            if (shown.size < BadgeBridge.MAX_STATUS_ICONS) shown.putIfAbsent(sbn.packageName, sbn)
        }
        val icons = shown.values.mapNotNull { BadgeBridge.statusIcon(applicationContext, it) }
        BadgeBridge.publishIcons(icons, apps.size)
    }

    /**
     * What Android's own bar would show an icon for. Wider than [countable]:
     * a download, a sync or music playing has an icon there though it is not
     * an unread thing, so the bar matches the phone rather than the badges.
     * Silent ("ambient") notifications sit only in the shade, and a group
     * summary repeats its children.
     */
    private fun inStatusBar(sbn: StatusBarNotification, ranking: NotificationListenerService.RankingMap?): Boolean {
        val n = sbn.notification ?: return false
        if (n.flags and Notification.FLAG_GROUP_SUMMARY != 0) return false
        // A conversation shown only as a bubble: Android keeps it out of the
        // shade and the bar, though it stays in the active list.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R &&
            n.bubbleMetadata?.isNotificationSuppressed == true
        ) return false
        val r = NotificationListenerService.Ranking()
        // No ranking means we cannot tell what Android does with it: leave it
        // out rather than count something the real bar does not show.
        if (ranking?.getRanking(sbn.key, r) != true) return false
        if (r.isAmbient) return false
        // Do not disturb hiding status bar icons for this one.
        if (r.suppressedVisualEffects and
            NotificationManager.Policy.SUPPRESSED_EFFECT_STATUS_BAR != 0
        ) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && r.isSuspended) return false
        // Silent notifications (importance low) stay out of the bar when the
        // person's "hide silent notifications in status bar" is on, Android's
        // default on most phones.
        if (r.importance <= NotificationManager.IMPORTANCE_LOW && hideSilentIcons) return false
        return true
    }

    /** Android's own "hide silent notifications in the status bar" switch. */
    @Volatile
    private var hideSilentIcons = true

    private fun readHideSilentIcons() {
        hideSilentIcons = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                getSystemService(NotificationManager::class.java)?.shouldHideSilentStatusBarIcons() ?: true
            } catch (_: Exception) {
                true
            }
        } else {
            false
        }
    }

    override fun onSilentStatusBarIconsVisibilityChanged(hideSilentStatusIcons: Boolean) {
        hideSilentIcons = hideSilentStatusIcons
        scheduleRecount(delayMs = 0L)
    }

    /**
     * What counts as an unread thing.
     *
     * Three exclusions, each of which would otherwise put a permanent badge on
     * an app that has nothing to tell you:
     *
     *  - ONGOING notifications are a music player, a download, a VPN, a
     *    navigation session. They are a status, not a message, and they never
     *    go away on their own, so badging them means a number that can never
     *    be cleared.
     *  - GROUP SUMMARIES are the collapsed header over a set of notifications
     *    that are ALSO in this list. Counting both double-counts every
     *    conversation in a messaging app.
     *  - NON-CLEARABLE ones the user cannot dismiss, for the same reason as
     *    ongoing: a badge you cannot get rid of by doing anything is not
     *    information, it is a defect the user will report.
     */
    private fun countable(sbn: StatusBarNotification): Boolean {
        if (sbn.isOngoing) return false
        if (!sbn.isClearable) return false
        val flags = sbn.notification?.flags ?: return false
        if (flags and Notification.FLAG_GROUP_SUMMARY != 0) return false
        return true
    }
}

/**
 * The one place Dart and the listener service meet.
 *
 * An object rather than an injected dependency because the two halves have
 * lifecycles that do not line up and neither one can own the other. The service
 * is constructed by the SYSTEM, whenever it feels like it, and destroyed the
 * same way; the channel belongs to the Flutter engine, which LauncherApplication
 * warms at process start. Either can exist without the other.
 *
 * So both register here and this holds the last known counts. A service that
 * connects before Dart is listening publishes into the cache; Dart asks for it
 * on start and gets the current answer rather than waiting for the next
 * notification to arrive.
 */
object BadgeBridge {

    const val CHANNEL = "g_launcher/notifications"

    private var channel: MethodChannel? = null
    private var service: NotificationBadgeService? = null

    /**
     * The last published counts, keyed "packageName#userSerial". Written from
     * the service's worker thread and read on the main thread.
     */
    @Volatile
    private var counts: Map<String, Int> = emptyMap()

    private val main = Handler(Looper.getMainLooper())

    /** One thread, so a set followed by a list still apply in send order. */
    private val io by lazy { java.util.concurrent.Executors.newSingleThreadExecutor() }

    /**
     * Run [work] on [io] and answer on main. A throw is answered as an error
     * rather than left unanswered, which would hang the Dart future forever.
     */
    private fun offMain(result: MethodChannel.Result, work: () -> Any?) {
        io.execute {
            val out = runCatching(work)
            main.post {
                out.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error("history", it.message, null) },
                )
            }
        }
    }

    fun setUp(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        val ch = MethodChannel(messenger, CHANNEL)

        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                // Whether the user has granted notification access. Read from
                // the system's own list rather than from a flag we keep,
                // because it can be revoked in Settings at any time and we are
                // not told.
                "isEnabled" -> result.success(isEnabled(app))

                // The full-page grant screen. There is no dialog form of this.
                "openSettings" -> {
                    openSettings(app)
                    result.success(null)
                }

                // Dart asking for the current state, on start or after coming
                // back from the settings screen. Answers from the cache when
                // the service is not bound, which is the honest empty map.
                "refresh" -> result.success(counts)

                // The custom status bar turning its notification icons on or
                // off. Off stops the rendering entirely; on asks for a recount
                // so the icons arrive without waiting for the next post.
                "setStatusIcons" -> {
                    iconsWanted = call.argument<Boolean>("on") == true
                    if (iconsWanted) {
                        val bound = service
                        if (bound != null) {
                            bound.recountSoon()
                        } else if (isEnabled(app)) {
                            // Granted but not bound: Android drops the binding
                            // across an app update and does not always restore
                            // it. Ask once; onListenerConnected recounts.
                            NotificationListenerService.requestRebind(
                                ComponentName(app, NotificationBadgeService::class.java),
                            )
                        }
                    } else {
                        statusIcons = mapOf("icons" to emptyList<Any>(), "apps" to 0)
                    }
                    // `bound` tells the settings page whether Android has the
                    // listener connected, so it can say why no icons show.
                    result.success(statusIcons + ("bound" to (service != null)))
                }

                // ── PHASE 9: NOTIFICATION HISTORY, OPT-IN, ON THE PHONE ──
                //
                // All four OFF THE MAIN THREAD. Each reads or deletes a file in
                // filesDir and every NotificationHistory method is
                // @Synchronized, so on the main thread these also waited for
                // whatever `record` was doing on the badge worker: a read,
                // parse and rewrite of up to 200 entries per notification
                // posted. With the platform and UI threads merged, that wait
                // was a frozen home screen.
                "historyEnabled" -> offMain(result) { NotificationHistory.enabled(app) }

                "historySet" -> {
                    val on = call.argument<Boolean>("on") == true
                    offMain(result) {
                        NotificationHistory.setEnabled(app, on)
                        null
                    }
                }

                "historyClear" -> offMain(result) {
                    NotificationHistory.clear(app)
                    null
                }

                "history" -> {
                    val limit = call.argument<Int>("limit") ?: 100
                    offMain(result) { NotificationHistory.list(app, limit) }
                }

                else -> result.notImplemented()
            }
        }

        channel = ch

        // A service that connected before the engine warmed has already cached
        // its counts. Hand them over rather than making Dart wait.
        if (counts.isNotEmpty()) push(counts)
    }

    /** Recount now, for the overlay asking for icons when it is configured. */
    fun recountSoon() {
        service?.recountSoon()
    }

    /** Debug readout: whether Android has the listener bound right now. */
    val bound: Boolean get() = service != null

    /**
     * Access granted but no listener bound: ask Android to bind it.
     *
     * Android drops the binding when the app is force-stopped or updated and
     * does not always restore it, which left badges and bar icons empty with
     * notification access plainly on. Called each time the launcher comes to
     * the front; a no-op while bound or while access is off.
     */
    fun ensureBound(context: Context) {
        if (service != null || !isEnabled(context)) return
        try {
            NotificationListenerService.requestRebind(
                ComponentName(context, NotificationBadgeService::class.java),
            )
        } catch (_: Exception) {
            // Not permitted this instant; the next start asks again.
        }
    }

    fun attachService(s: NotificationBadgeService) {
        service = s
    }

    fun detachService(s: NotificationBadgeService) {
        if (service === s) service = null
    }

    // ─── STATUS BAR ICONS ───────────────────────────────────────────────────

    /** TEMP-PROBE: what the last recount put in the bar; remove after. */
    @Volatile
    var probe: String = ""

    const val MAX_STATUS_ICONS = 5
    private const val ICON_PX = 48

    /** Set by Dart while the custom status bar shows notification icons. */
    @Volatile
    var iconsWanted = false
        private set

    private val iconCache = LruCache<String, ByteArray>(32)

    @Volatile
    private var statusIcons: Map<String, Any> = mapOf("icons" to emptyList<Any>(), "apps" to 0)

    /** One app's small icon as a white PNG, its accent colour and its package. */
    fun statusIcon(context: Context, sbn: StatusBarNotification): Map<String, Any>? {
        val n = sbn.notification ?: return null
        val icon = n.smallIcon ?: return null
        @Suppress("DEPRECATION")
        val key = "${sbn.packageName}:${n.icon}"
        val png = iconCache.get(key) ?: render(context, icon)?.also { iconCache.put(key, it) } ?: return null
        return mapOf("pkg" to sbn.packageName, "png" to png, "color" to n.color, "key" to key)
    }

    private fun render(context: Context, icon: android.graphics.drawable.Icon): ByteArray? = try {
        val d = icon.loadDrawable(context)?.mutate()
        if (d == null) {
            null
        } else {
            val bmp = Bitmap.createBitmap(ICON_PX, ICON_PX, Bitmap.Config.ARGB_8888)
            // Android draws small icons as a white shape, whatever the app
            // shipped; tinting here makes a coloured one behave the same.
            d.setTint(Color.WHITE)
            d.setBounds(0, 0, ICON_PX, ICON_PX)
            d.draw(Canvas(bmp))
            val out = ByteArrayOutputStream()
            bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
            bmp.recycle()
            out.toByteArray()
        }
    } catch (_: Exception) {
        null
    }

    fun publishIcons(icons: List<Map<String, Any>>, apps: Int) {
        // The bar over other apps redraws from its own copy; Dart only hears
        // about a change.
        StatusOverlay.onIcons(icons, apps)
        val next = mapOf("icons" to icons, "apps" to apps)
        val same = apps == statusIcons["apps"] &&
            icons.map { it["key"] } == (statusIcons["icons"] as List<*>).map { (it as Map<*, *>)["key"] }
        if (same) return
        statusIcons = next
        val ch = channel ?: return
        main.post { ch.invokeMethod("statusIcons", next) }
    }

    @Synchronized
    fun publish(next: Map<String, Int>) {
        if (next == counts) return
        counts = next
        push(next)
    }

    private fun push(next: Map<String, Int>) {
        val ch = channel ?: return
        // The channel is not thread safe and this arrives on the service's own
        // thread. Posting to the main looper is not optional here.
        main.post { ch.invokeMethod("badges", next) }
    }

    /**
     * Is our listener in the system's enabled list?
     *
     * The stored setting is a colon-separated list of flattened component
     * names, and the correct test is on the COMPONENT rather than on the
     * package: a `contains(packageName)` check is the common shortcut and it
     * returns true for any app whose package name happens to contain ours as a
     * substring.
     */
    fun isEnabled(context: Context): Boolean {
        val me = ComponentName(context, NotificationBadgeService::class.java)
        // Android's own record (8.1+). The secure setting below is only a
        // mirror of it and can claim access that the system does not grant.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            val nm = context.getSystemService(android.app.NotificationManager::class.java)
            if (nm != null) return nm.isNotificationListenerAccessGranted(me)
        }
        val raw = Settings.Secure.getString(
            context.contentResolver,
            "enabled_notification_listeners",
        ) ?: return false

        return raw.split(':').any {
            val c = ComponentName.unflattenFromString(it)
            c != null && c == me
        }
    }

    fun openSettings(context: Context) {
        // Straight to G Launcher's own switch where Android has that page.
        if (PermissionGuide.open(context, PermissionGuide.NOTIFICATIONS, null)) return
        val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            // Launched from an application context in some paths, and a
            // non-Activity context cannot start an Activity without this.
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            context.startActivity(intent)
        } catch (_: Exception) {
            // A handful of OEM builds do not expose the screen. Falling back to
            // the app's own settings page is better than a crash, and better
            // than nothing happening when the user taps Allow.
            try {
                context.startActivity(
                    Intent(Settings.ACTION_SETTINGS)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
            } catch (_: Exception) {
            }
        }
    }
}
