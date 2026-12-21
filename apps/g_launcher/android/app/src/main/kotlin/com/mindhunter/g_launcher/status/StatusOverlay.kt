package com.mindhunter.g_launcher.status

import android.accessibilityservice.AccessibilityService
import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.PorterDuff
import android.graphics.PorterDuffColorFilter
import android.graphics.RectF
import android.graphics.Typeface
import android.media.AudioManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.BatteryManager
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.os.SystemClock
import android.text.format.DateFormat
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import androidx.core.content.ContextCompat
import org.json.JSONObject
import java.util.Calendar

/**
 * The sticker bar over other apps.
 *
 * ─── DRAWN OVER ANDROID'S BAR, NOT INSTEAD OF IT ───────────────────────────
 *
 * Android's own bar stays where it is; this is an accessibility overlay laid
 * over it, opaque so its icons do not show through, and NOT_TOUCHABLE so a
 * swipe down still reaches the real bar and opens the shade. Hiding another
 * app's bar is not something a launcher can do, and would break the shade if
 * it could.
 *
 * ─── NATIVE, SO NOTHING WAKES FLUTTER ──────────────────────────────────────
 *
 * The launcher's Flutter engine is idle while another app is in front, and
 * this keeps it that way: the clock, battery, network and ringer come from
 * broadcasts the system sends anyway, notification icons from the listener
 * the badges already run, and stickers from PNGs the Dart side rasterised
 * when the pack was worn. It redraws on those events and at no other time.
 *
 * ─── WHEN IT STEPS ASIDE ───────────────────────────────────────────────────
 *
 * Gone while the launcher is in front (the desktop draws its own bar), while
 * the screen is off or locked, and while the app in front hides the status
 * bar (video, games), read from the overlay's own window insets.
 */
object StatusOverlay {

    private const val PREFS = "status_overlay"
    private const val KEY = "config"

    private val main = Handler(Looper.getMainLooper())

    /**
     * ─── SYSTEM READS OFF THE MAIN THREAD (ANR) ─────────────────────────────
     *
     * The bar is drawn over every app, so its receiver runs for as long as the
     * accessibility service is on. ACTION_BATTERY_CHANGED alone arrives every
     * few seconds while charging, and each one asked the radio for the SIM
     * state, the signal and the generation on the main thread, which is also
     * the launcher's UI thread. The toggles (Bluetooth, do not disturb, alarm,
     * data switch, airplane, location) were the same kind of binder call. They
     * now read on this thread and only the result is applied on main.
     */
    private val bg: Handler by lazy {
        Handler(HandlerThread("g-status-overlay").apply { start() }.looper)
    }

    /**
     * Runs [read] on [bg], then [apply] on main. Keyed by [key] so a burst of
     * broadcasts collapses into the latest read rather than a queue of them.
     */
    internal fun <T> offMain(key: Any, read: () -> T, apply: (T) -> Unit) {
        bg.removeCallbacksAndMessages(key)
        bg.postAtTime({
            val value = read()
            main.post { apply(value) }
        }, key, SystemClock.uptimeMillis())
    }

    /** Debug builds only: why the bar is or is not on screen, tag GStatusWin. */
    internal fun trace(msg: String) {
        val s = service ?: return
        if ((s.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
            android.util.Log.d("GStatusWin", msg)
        }
    }

    private var service: AccessibilityService? = null
    private var view: OverlayView? = null
    private var config: OverlayConfig? = null

    // Set by the launcher Activity on start; false until then, so an overlay
    // restored after a reboot shows over whatever is in front.
    private var launcherOnTop = false
    private var screenOn = true
    private var keyguard: KeyguardManager? = null

    /**
     * Asked live, never cached: Android can deliver SCREEN_ON after a quick
     * fingerprint unlock, which left a stored flag stuck on "locked" and the
     * bar hidden until the next lock.
     */
    private val locked: Boolean
        get() = keyguard?.isKeyguardLocked == true
    private var appShowsBar = true

    /** From the Dart side whenever the worn pack or the person's choices change. */
    fun configure(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, json).apply()
        main.post {
            config = OverlayConfig.parse(json)
            sync()
            service?.let { if (!launcherOnTop) resample(it) }
        }
    }

    /** Debug builds: the last few window events, newest first. */
    private val recent = ArrayDeque<String>()

    fun noteEvent(e: String) {
        main.post {
            recent.addFirst(e)
            while (recent.size > 4) recent.removeLast()
        }
    }

    /** One line on why the bar is or is not shown, for the debug readout. */
    fun debugState(): String {
        val c = config
        return "service=${service != null} mode=${c?.mode ?: "none"} enabled=${c?.enabled} " +
            "window=${view != null} shown=${shown()} launcherOnTop=$launcherOnTop " +
            "screenOn=$screenOn locked=$locked appShowsBar=$appShowsBar systemUi=$systemUiOnTop\n" +
            recent.joinToString("\n")
    }

    /** True when the overlay has a service to draw through. */
    val available: Boolean get() = service != null

    /** Whether the notification icons should be rendered for the overlay. */
    val wantsIcons: Boolean get() = config?.let { it.enabled && it.notifications } == true

    fun attach(service: AccessibilityService) {
        main.post {
            this.service = service
            if (config == null) {
                val saved = service.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    .getString(KEY, null)
                if (saved != null) config = OverlayConfig.parse(saved)
            }
            keyguard = service.getSystemService(KeyguardManager::class.java)
            sync()
        }
    }

    fun detach() {
        main.post {
            remove()
            service = null
        }
    }

    /**
     * From StatusRow: whether the launcher has hidden Android's bar right
     * now. The desktop does; its own pages (Settings) leave it showing, and
     * the bar must then be opaque or every icon is drawn twice.
     */
    fun setLauncherHidesBar(hidden: Boolean) {
        main.post {
            launcherHidesBar = hidden
            view?.androidBarVisible = !hidden
            view?.invalidate()
        }
    }

    private var launcherHidesBar = true

    /** From the launcher Activity: the desktop draws its own bar while in front. */
    fun setLauncherOnTop(onTop: Boolean) {
        main.post {
            launcherOnTop = onTop
            view?.onHome = onTop
            sync()
            view?.invalidate()
        }
    }

    /** Notification icons, as the badge listener renders them (white PNGs). */
    fun onIcons(icons: List<Map<String, Any>>, apps: Int) {
        val decoded = icons.mapNotNull { m ->
            val png = m["png"] as? ByteArray ?: return@mapNotNull null
            val bmp = BitmapFactory.decodeByteArray(png, 0, png.size) ?: return@mapNotNull null
            NoteIcon(bmp, (m["color"] as? Int) ?: 0)
        }
        main.post {
            view?.notes = decoded
            view?.apps = apps
            view?.invalidate()
        }
    }

    // ── Window ──────────────────────────────────────────────────────────────

    /** Adds, removes or redraws the overlay to match the current state. */
    private fun sync() {
        val s = service
        val c = config
        if (s != null) subscribe(s, c?.enabled == true)
        trace(
            "sync service=${s != null} config=${c != null} enabled=${c?.enabled} mode=${c?.mode} " +
                "launcherOnTop=$launcherOnTop screenOn=$screenOn locked=$locked " +
                "appShowsBar=$appShowsBar systemUi=$systemUiOnTop view=${view != null}",
        )
        if (s == null || c == null || !c.enabled) {
            remove()
            return
        }
        if (view == null) add(s, c) else view?.applyConfig(c)
        view?.let(::show)
    }

    /**
     * The full bar is drawn on the desktop too, so home and apps share one
     * drawing; stickers mode leaves the desktop to Flutter's bar.
     */
    private fun shown() = (!launcherOnTop || config?.stickersOnly == false) &&
        // The desktop hides Android's bar itself (StatusRow), which the
        // insets read as a full screen app; that signal is for other apps.
        screenOn && !locked && (appShowsBar || launcherOnTop) &&
        (STAY_OVER_SHADE || !systemUiOnTop)

    /** True while this native bar is the one on the desktop (Flutter steps aside). */
    val drawsHome: Boolean
        get() = service != null && config?.let { it.enabled && !it.stickersOnly } == true

    /** Experiment: keep the bar over Android's shade's top row. */
    private const val STAY_OVER_SHADE = false

    // ── The app in front ────────────────────────────────────────────────────

    /** Android's shade, recents or another System UI window is up. */
    private var systemUiOnTop = false

    /**
     * From the gestures service: a window came to the front. Used for two
     * things only, both decided from the package and class names, never the
     * window's content: hide over System UI (the shade and friends), and take
     * the app's own bar colour in the full bar.
     */
    fun onWindow(pkg: String, cls: String?) {
        main.post {
            val s = service ?: return@post
            if (pkg == s.packageName) return@post // the desktop draws its own bar
            systemUiOnTop = pkg == SYSTEM_UI
            subscribe(s, true)
            if (!systemUiOnTop) resample(s)
            view?.let {
                show(it)
                it.invalidate()
            }
        }
    }

    /**
     * Any sign of life from an app while the bar is hidden for System UI.
     *
     * Samsung sends one window event when the shade opens and NOTHING when it
     * closes, so the app underneath never announces it is back. It does
     * redraw, scroll or get tapped within moments, though; the first such
     * event from anything but System UI means the shade is gone.
     */
    /**
     * The launcher's window got focus back. The desktop sends no accessibility
     * events of its own (its semantics are off), so after Android's shade
     * closes over the home screen this is the only sign it is gone.
     */
    fun onLauncherFocus() {
        main.post {
            // Called on every tap of the desktop: show() only touches the
            // window when its visibility actually changes.
            if (systemUiOnTop) {
                systemUiOnTop = false
                service?.let { subscribe(it, true) }
            }
            view?.let(::show)
        }
    }

    fun onAppActivity(pkg: String) {
        main.post {
            val s = service ?: return@post
            if (!systemUiOnTop || pkg == SYSTEM_UI) return@post
            systemUiOnTop = false
            subscribe(s, true)
            resample(s)
            view?.let {
                show(it)
                it.invalidate()
            }
        }
    }

    /**
     * App colour: read the colour just under the bar a moment after an app
     * comes up (it may still be drawing), and paint the bar to match. Off
     * when the person chose the pack's colour.
     */
    private fun resample(s: AccessibilityService) {
        main.removeCallbacks(sampleRunnable)
        if (config?.appColour != true) {
            view?.appBar = null
            return
        }
        main.postDelayed(sampleRunnable, SAMPLE_DELAY_MS)
    }

    private val sampleRunnable = Runnable {
        val s = service ?: return@Runnable
        if (launcherOnTop || systemUiOnTop) return@Runnable
        BarColorSampler.sample(s, statusBarHeight(s) + (6 * s.resources.displayMetrics.density).toInt()) { color ->
            view?.let {
                it.appBar = color
                it.invalidate()
            }
        }
    }

    private const val SAMPLE_DELAY_MS = 350L

    /**
     * Window events are subscribed only while something is drawn over other
     * apps, so the service costs nothing extra when the feature is off. The
     * XML config keeps declaring none. While hidden for System UI, the app
     * activity events above are added, and dropped again once the bar is back,
     * so the chattier types never run for long.
     */
    private fun subscribe(s: AccessibilityService, on: Boolean) {
        val info = s.serviceInfo ?: return
        val base = android.view.accessibility.AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED
        val waiting = android.view.accessibility.AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED or
            android.view.accessibility.AccessibilityEvent.TYPE_VIEW_SCROLLED or
            android.view.accessibility.AccessibilityEvent.TYPE_VIEW_CLICKED
        val want = when {
            !on -> 0
            systemUiOnTop -> base or waiting
            else -> base
        }
        if (!on) systemUiOnTop = false
        if (info.eventTypes == want) return
        info.eventTypes = want
        info.notificationTimeout = if (on) 100L else 0L
        s.serviceInfo = info
    }

    private const val SYSTEM_UI = "com.android.systemui"

    /**
     * Hidden by alpha rather than GONE: a window whose only view is gone may
     * stop receiving insets, and the insets are how it learns to come back.
     */
    private fun show(v: View) {
        val a = if (shown()) 1f else 0f
        if (v.alpha != a) {
            v.alpha = a
            v.invalidate()
        }
    }

    private fun add(s: AccessibilityService, c: OverlayConfig) {
        val wm = s.getSystemService(WindowManager::class.java) ?: return
        val v = OverlayView(s, c)
        // The launcher may have come to the front before this window existed.
        v.onHome = launcherOnTop
        v.androidBarVisible = !launcherHidesBar
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            statusBarHeight(s),
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
            title = "G Launcher status bar"
        }
        // The app in front hiding its bar (video, games) shows here as the
        // status bar inset turning invisible.
        v.setOnApplyWindowInsetsListener { view, insets ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                // Only trusted when the overlay window actually carries the
                // status bar source; an overlay that is not given one reports
                // the bar as invisible all the time.
                val type = WindowInsets.Type.statusBars()
                val hasSource = insets.getInsetsIgnoringVisibility(type).top > 0
                appShowsBar = !hasSource || insets.isVisible(type)
                trace("insets hasSource=$hasSource visible=${insets.isVisible(type)}")
                show(view)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                (view as OverlayView).cutoutRight =
                    insets.displayCutout?.boundingRects
                        ?.firstOrNull { it.top == 0 }?.right?.toFloat()
                // Android's bar is never shorter than the camera cutout; match
                // its height so the row sits on Android's own centre line.
                val safeTop = insets.displayCutout?.safeInsetTop ?: 0
                val lp = view.layoutParams as? WindowManager.LayoutParams
                if (lp != null && safeTop > lp.height) {
                    lp.height = safeTop
                    try {
                        wm.updateViewLayout(view, lp)
                    } catch (_: Exception) {
                        // Window already gone with the service.
                    }
                }
                view.invalidate()
            }
            insets
        }
        try {
            wm.addView(v, params)
        } catch (e: Exception) {
            trace("addView failed: $e")
            return
        }
        trace("overlay window added")
        view = v
        register(s)
        // The badge listener only recounts on a notification change, so a bar
        // that appears (gestures just switched on, a reboot) would show no
        // notifications until the next one arrived. Ask for the count now.
        if (wantsIcons) com.mindhunter.g_launcher.system.BadgeBridge.recountSoon()
    }

    private fun remove() {
        val v = view ?: return
        val s = service
        view = null
        unregister(s)
        try {
            s?.getSystemService(WindowManager::class.java)?.removeView(v)
        } catch (_: Exception) {
            // Already gone with the service.
        }
    }

    /** Android's real bar height, cutout included (see [SystemBarMetrics]). */
    private fun statusBarHeight(context: Context): Int = SystemBarMetrics.height(context)

    // ── Events ──────────────────────────────────────────────────────────────

    private var networkCallback: ConnectivityManager.NetworkCallback? = null

    /** Android's "Mobile data" switch changes; no permission needed to read it. */
    private val mobileDataObserver = object : android.database.ContentObserver(main) {
        override fun onChange(selfChange: Boolean) {
            view?.let {
                it.readToggles()
                it.invalidate()
            }
        }
    }

    /** Data activity over mobile data (the arrows). Kept to unregister it. */
    private var activityCallback: Any? = null

    private fun onDataActivity(direction: Int) {
        main.post {
            val v = view ?: return@post
            val inbound = direction == android.telephony.TelephonyManager.DATA_ACTIVITY_IN ||
                direction == android.telephony.TelephonyManager.DATA_ACTIVITY_INOUT
            val outbound = direction == android.telephony.TelephonyManager.DATA_ACTIVITY_OUT ||
                direction == android.telephony.TelephonyManager.DATA_ACTIVITY_INOUT
            // Redraw only on a change: the arrows flicker with traffic, the bar
            // should not.
            if (inbound != v.dataIn || outbound != v.dataOut) {
                v.dataIn = inbound
                v.dataOut = outbound
                if (v.mobileData) v.invalidate()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun listenDataActivity(context: Context, on: Boolean) {
        val tm = context.getSystemService(android.telephony.TelephonyManager::class.java)
            ?.let(::dataPhone) ?: return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (on) {
                    val cb = object : android.telephony.TelephonyCallback(),
                        android.telephony.TelephonyCallback.DataActivityListener {
                        override fun onDataActivity(direction: Int) = this@StatusOverlay.onDataActivity(direction)
                    }
                    tm.registerTelephonyCallback(context.mainExecutor, cb)
                    activityCallback = cb
                } else {
                    (activityCallback as? android.telephony.TelephonyCallback)?.let { tm.unregisterTelephonyCallback(it) }
                    activityCallback = null
                }
            } else {
                if (on) {
                    val l = object : android.telephony.PhoneStateListener() {
                        override fun onDataActivity(direction: Int) = this@StatusOverlay.onDataActivity(direction)
                    }
                    tm.listen(l, android.telephony.PhoneStateListener.LISTEN_DATA_ACTIVITY)
                    activityCallback = l
                } else {
                    (activityCallback as? android.telephony.PhoneStateListener)
                        ?.let { tm.listen(it, android.telephony.PhoneStateListener.LISTEN_NONE) }
                    activityCallback = null
                }
            }
        } catch (_: Exception) {
            // A phone that will not tell us: the arrows stay unlit.
            activityCallback = null
        }
    }

    private val recheck = Runnable { view?.let(::show) }

    private const val UNLOCK_RECHECK_MS = 700L

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val v = view ?: return
            when (intent.action) {
                Intent.ACTION_SCREEN_OFF -> screenOn = false
                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> {
                    screenOn = true
                    // The keyguard may still be animating away; look again.
                    main.removeCallbacks(recheck)
                    main.postDelayed(recheck, UNLOCK_RECHECK_MS)
                }
                Intent.ACTION_BATTERY_CHANGED -> {
                    v.readBattery(intent)
                    v.readCell()
                }
                AudioManager.RINGER_MODE_CHANGED_ACTION -> v.readRinger()
                HOTSPOT_CHANGED -> v.hotspot = intent.getIntExtra("wifi_state", 0) == HOTSPOT_ON
                Intent.ACTION_TIME_TICK, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> Unit
                else -> v.readToggles()
            }
            show(v)
            if (v.alpha > 0f) v.invalidate()
        }
    }

    private fun register(context: Context) {
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_TIME_TICK)
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_USER_PRESENT)
            addAction(Intent.ACTION_BATTERY_CHANGED)
            addAction(AudioManager.RINGER_MODE_CHANGED_ACTION)
            // The indicators: each is Android's own broadcast, no permission.
            addAction(android.bluetooth.BluetoothAdapter.ACTION_STATE_CHANGED)
            // Connections, for phones that grant them; audio routes cover the rest.
            addAction(android.bluetooth.BluetoothAdapter.ACTION_CONNECTION_STATE_CHANGED)
            addAction(android.app.NotificationManager.ACTION_INTERRUPTION_FILTER_CHANGED)
            addAction(android.app.AlarmManager.ACTION_NEXT_ALARM_CLOCK_CHANGED)
            addAction(Intent.ACTION_AIRPLANE_MODE_CHANGED)
            addAction(HOTSPOT_CHANGED)
        }
        context.getSystemService(AudioManager::class.java)
            ?.registerAudioDeviceCallback(audioRoutes, main)
        // The battery broadcast is sticky, so registering returns the level now.
        ContextCompat.registerReceiver(
            context, receiver, filter, ContextCompat.RECEIVER_NOT_EXPORTED,
        )?.let { view?.readBattery(it) }
        view?.readRinger()
        view?.readToggles()
        // The hotspot broadcast is sticky: a null receiver returns its last value.
        ContextCompat.registerReceiver(
            context, null, IntentFilter(HOTSPOT_CHANGED), ContextCompat.RECEIVER_NOT_EXPORTED,
        )?.let { view?.hotspot = it.getIntExtra("wifi_state", 0) == HOTSPOT_ON }

        val cm = context.getSystemService(ConnectivityManager::class.java) ?: return
        val cb = object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) {
                val transport = when {
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> Transport.WIFI
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> Transport.CELL
                    else -> Transport.NONE
                }
                // RSSI rides on the capabilities (API 29+); no permission.
                val level = if (transport == Transport.WIFI && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    @Suppress("DEPRECATION")
                    android.net.wifi.WifiManager.calculateSignalLevel(caps.signalStrength, 5)
                } else {
                    4
                }
                val vpn = caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)
                trace("net transport=$transport vpn=$vpn caps=$caps")
                main.post {
                    view?.let {
                        it.vpn = vpn
                        it.transport = transport
                        it.wifiLevel = if (transport == Transport.WIFI) level else -1
                        it.readCell()
                        it.invalidate()
                    }
                }
            }

            override fun onLost(network: Network) {
                main.post {
                    view?.let {
                        it.transport = Transport.NONE
                        it.vpn = false
                        it.wifiLevel = -1
                        it.readCell()
                        it.invalidate()
                    }
                }
            }
        }
        try {
            cm.registerDefaultNetworkCallback(cb)
            networkCallback = cb
            val sub = android.telephony.SubscriptionManager.getDefaultDataSubscriptionId()
            for (key in listOf("mobile_data", "mobile_data$sub")) {
                context.contentResolver.registerContentObserver(
                    android.provider.Settings.Global.getUriFor(key), false, mobileDataObserver,
                )
            }
            listenDataActivity(context, true)
            listenSignals(context, true)
        } catch (_: Exception) {
            // Too many callbacks registered app-wide; the glyph stays as it was.
        }
    }

    private fun unregister(context: Context?) {
        context ?: return
        try {
            context.unregisterReceiver(receiver)
        } catch (_: Exception) {
        }
        networkCallback?.let {
            try {
                context.getSystemService(ConnectivityManager::class.java)
                    ?.unregisterNetworkCallback(it)
            } catch (_: Exception) {
            }
        }
        networkCallback = null
        try {
            context.contentResolver.unregisterContentObserver(mobileDataObserver)
        } catch (_: Exception) {
        }
        listenDataActivity(context, false)
        listenSignals(context, false)
        try {
            context.getSystemService(AudioManager::class.java)?.unregisterAudioDeviceCallback(audioRoutes)
        } catch (_: Exception) {
        }
    }

    /** A Bluetooth headset, speaker or car coming and going shows or hides the icon. */
    private val audioRoutes = object : android.media.AudioDeviceCallback() {
        override fun onAudioDevicesAdded(added: Array<out android.media.AudioDeviceInfo>) {
            view?.readToggles()
        }

        override fun onAudioDevicesRemoved(removed: Array<out android.media.AudioDeviceInfo>) {
            view?.readToggles()
        }
    }

    /** One signal listener per active SIM, so each SIM's bars move live. */
    private val signalCallbacks = ArrayList<Pair<android.telephony.TelephonyManager, Any>>()

    @Suppress("DEPRECATION")
    private fun listenSignals(context: Context, on: Boolean) {
        for ((tm, cb) in signalCallbacks) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    (cb as? android.telephony.TelephonyCallback)?.let { tm.unregisterTelephonyCallback(it) }
                } else {
                    (cb as? android.telephony.PhoneStateListener)
                        ?.let { tm.listen(it, android.telephony.PhoneStateListener.LISTEN_NONE) }
                }
            } catch (_: Exception) {
            }
        }
        signalCallbacks.clear()
        if (!on) return
        val base = context.getSystemService(android.telephony.TelephonyManager::class.java) ?: return
        for (tm in simPhones(context, base)) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    val cb = object : android.telephony.TelephonyCallback(),
                        android.telephony.TelephonyCallback.SignalStrengthsListener {
                        override fun onSignalStrengthsChanged(s: android.telephony.SignalStrength) {
                            view?.readCell()
                        }
                    }
                    tm.registerTelephonyCallback(context.mainExecutor, cb)
                    signalCallbacks += tm to cb
                } else {
                    val l = object : android.telephony.PhoneStateListener() {
                        override fun onSignalStrengthsChanged(s: android.telephony.SignalStrength) {
                            view?.readCell()
                        }
                    }
                    tm.listen(l, android.telephony.PhoneStateListener.LISTEN_SIGNAL_STRENGTHS)
                    signalCallbacks += tm to l
                }
            } catch (_: Exception) {
                // This SIM will not report; its bars move with the other events.
            }
        }
    }
}

/**
 * One TelephonyManager per ready SIM slot, in slot order, as Android shows
 * one signal per SIM. No permission: the subscription ids per slot and the
 * signal level are both open. Falls back to the data SIM alone.
 */
@Suppress("DEPRECATION")
internal fun simPhones(
    context: Context,
    base: android.telephony.TelephonyManager,
): List<android.telephony.TelephonyManager> {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        try {
            val sm = context.getSystemService(android.telephony.SubscriptionManager::class.java)
            val slots = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) base.activeModemCount else base.phoneCount
            val phones = (0 until slots)
                .filter { base.getSimState(it) == android.telephony.TelephonyManager.SIM_STATE_READY }
                .mapNotNull { slot -> sm?.getSubscriptionIds(slot)?.firstOrNull() }
                .filter { it != android.telephony.SubscriptionManager.INVALID_SUBSCRIPTION_ID }
                .map { base.createForSubscriptionId(it) }
            if (phones.isNotEmpty()) return phones
        } catch (_: Exception) {
            // Fall through to the data SIM.
        }
    }
    return listOf(dataPhone(base))
}

internal enum class Transport { WIFI, CELL, NONE }

/**
 * The TelephonyManager of the SIM that carries mobile data. On dual SIM
 * phones the plain one may speak for no SIM at all. No permission needed.
 */
internal fun dataPhone(tm: android.telephony.TelephonyManager): android.telephony.TelephonyManager {
    val sub = android.telephony.SubscriptionManager.getDefaultDataSubscriptionId()
    return if (sub != android.telephony.SubscriptionManager.INVALID_SUBSCRIPTION_ID) {
        tm.createForSubscriptionId(sub)
    } else {
        tm
    }
}

/** Android's hotspot broadcast; hidden in the SDK but sent on every version. */
private const val HOTSPOT_CHANGED = "android.net.wifi.WIFI_AP_STATE_CHANGED"
private const val HOTSPOT_ON = 13

internal class NoteIcon(val bitmap: Bitmap, val color: Int)

/** What the Dart side resolved from the worn pack and the person's choices. */
internal data class OverlayConfig(
    val enabled: Boolean,
    val background: Int,
    val ink: Int,
    val clock: Int,
    val clockBold: Boolean,
    val clockMono: Boolean,
    val battery: String,
    val frame: Int,
    val fill: Int,
    val low: Int,
    val text: Int,
    val percent: String,
    val segments: Int,
    val files: Map<String, String>,
    val showBuddy: Boolean,
    val showRider: Boolean,
    val notifications: Boolean,
    val appColours: Boolean,
    val maxIcons: Int,
    /** The rider bobs (Phase 5, opt in). */
    val motion: Boolean,
    /** "stickers": Android's bar stays, only stickers are drawn. "full": the whole bar. */
    val mode: String,
    /** Person's fine tune for the rider over Android's battery, dp; positive is left. */
    val riderNudge: Float,
    /** Phone family, for where Android puts its battery. */
    val family: String,
    /** The pack sets no background: take each app's own bar colour. */
    val appColour: Boolean,
    /** The pack paints its own bar background; otherwise home is see-through. */
    val packBackground: Boolean,
    /** "android" or "ios": the Wi-Fi, signal and clock style. */
    val iconSet: String,
    /** "icons", "dot" or "none", as Samsung's own notification style. */
    val noteStyle: String,
    val showWifi: Boolean,
    val showSignal: Boolean,
    val showSound: Boolean,
    /** Desktop bar strength, 0 to 1; negative follows the pack. */
    val bgAlpha: Float,
    /** The launcher's badge style, for the "badge" notification style. */
    val badgeStyle: String,
    val badgeColor: Int,
    val badgeAlpha: Float,
    val showBluetooth: Boolean,
    val showDnd: Boolean,
    val showAlarm: Boolean,
    val showVpn: Boolean,
    val showAirplane: Boolean,
    val showHotspot: Boolean,
    val showLocation: Boolean,
    /** 4G/5G beside the signal; needs the phone-state permission. */
    val showNetworkType: Boolean,
    /** "pack", "light", "regular" or "bold". */
    val clockWeight: String,
    /** "pack", "system", "mono", "condensed" or "serif". */
    val clockFont: String,
) {
    val ios: Boolean get() = iconSet == "ios"
    val hyperos: Boolean get() = iconSet == "hyperos"

    val stickersOnly: Boolean get() = mode != "full"

    /**
     * This look with every icon and the clock in [tone], for an app whose
     * own bar is light and wants dark icons, as Android would draw them.
     */
    fun toned(tone: Int) = copy(ink = tone, clock = tone, frame = tone, text = tone)

    companion object {
        fun parse(json: String): OverlayConfig? = try {
            val j = JSONObject(json)
            val f = j.optJSONObject("files")
            val files = HashMap<String, String>()
            f?.keys()?.forEach { k -> files[k] = f.getString(k) }
            OverlayConfig(
                enabled = j.optBoolean("enabled"),
                background = j.optLong("background", 0xFF000000).toInt(),
                ink = j.optLong("ink", 0xFFFFFFFF).toInt(),
                clock = j.optLong("clock", 0xFFFFFFFF).toInt(),
                clockBold = j.optBoolean("clockBold"),
                clockMono = j.optBoolean("clockMono"),
                battery = j.optString("battery", "pill"),
                frame = j.optLong("frame", 0xFFFFFFFF).toInt(),
                fill = j.optLong("fill", 0xFF3DDC84).toInt(),
                low = j.optLong("low", 0xFFFF5A5A).toInt(),
                text = j.optLong("text", 0xFFFFFFFF).toInt(),
                percent = j.optString("percent", "inside"),
                segments = j.optInt("segments", 5).coerceIn(3, 10),
                files = files,
                showBuddy = j.optBoolean("showBuddy", true),
                showRider = j.optBoolean("showRider", true),
                notifications = j.optBoolean("notifications", true),
                appColours = j.optBoolean("appColours"),
                maxIcons = j.optInt("maxIcons", 3).coerceIn(1, 5),
                motion = j.optBoolean("motion"),
                mode = j.optString("mode", "stickers"),
                riderNudge = j.optDouble("riderNudge", 0.0).toFloat().coerceIn(-16f, 16f),
                family = j.optString("family", "android"),
                appColour = j.optBoolean("appColour"),
                packBackground = j.optBoolean("packBackground"),
                iconSet = j.optString("iconSet", "android"),
                noteStyle = j.optString("noteStyle", "icons"),
                showWifi = j.optBoolean("showWifi", true),
                showSignal = j.optBoolean("showSignal", true),
                showSound = j.optBoolean("showSound", true),
                bgAlpha = j.optDouble("bgAlpha", -1.0).toFloat().coerceAtMost(1f),
                badgeStyle = j.optString("badgeStyle", "count"),
                badgeColor = j.optLong("badgeColor", 0xFFE5484D).toInt(),
                badgeAlpha = j.optDouble("badgeAlpha", 1.0).toFloat().coerceIn(0.3f, 1f),
                showBluetooth = j.optBoolean("showBluetooth", true),
                showDnd = j.optBoolean("showDnd", true),
                showAlarm = j.optBoolean("showAlarm", true),
                showVpn = j.optBoolean("showVpn", true),
                showAirplane = j.optBoolean("showAirplane", true),
                showHotspot = j.optBoolean("showHotspot", true),
                showLocation = j.optBoolean("showLocation"),
                showNetworkType = j.optBoolean("showNetworkType"),
                clockWeight = j.optString("clockWeight", "pack"),
                clockFont = j.optString("clockFont", "pack"),
            )
        } catch (_: Exception) {
            null
        }
    }
}

/** The bar itself, drawn with a Canvas: the same parts as the desktop's. */
internal class OverlayView(context: Context, config: OverlayConfig) : View(context) {

    private companion object {
        const val BOB_FRAME_MS = 66L
        const val DARK_INK = 0xFF1F1F1F.toInt() // theme-exempt: Android's dark status icons
        const val BOB_PERIOD_MS = 2800L
        /** Air between system icons, measured on Android's own bar. */
        const val ICON_GAP_DP = 4.5f
    }

    private val density = resources.displayMetrics.density
    private fun dp(v: Float) = v * density

    /** Android's bar sizes on this phone, read once (see [SystemBarMetrics]). */
    private val metrics: SystemBarMetrics
        get() = SystemBarMetrics.of(context)

    private enum class IconStyle { AOSP, ONE_UI, HYPER, IOS }

    /**
     * The person's set, where "android" means this phone's own Android: One
     * UI's arcs and bars on Samsung, HyperOS's on Xiaomi, AOSP elsewhere.
     */
    private fun iconStyle(c: OverlayConfig) = when {
        c.ios -> IconStyle.IOS
        c.hyperos -> IconStyle.HYPER
        c.family == "samsung" -> IconStyle.ONE_UI
        c.family == "xiaomi" -> IconStyle.HYPER
        else -> IconStyle.AOSP
    }

    private var cfg = config
    private val stickers = HashMap<String, Bitmap>()

    var notes: List<NoteIcon> = emptyList()

    /** The app in front's own bar colour, when the pack takes it. */
    var appBar: AppBarColors.BarColor? = null

    /**
     * On the desktop a pack without its own background is see-through, so
     * the wallpaper shows as it always has; a soft shadow keeps icons legible.
     */
    var onHome = false

    /**
     * Android's own bar is showing under this one. The desktop hides it, but
     * the launcher's own pages (Settings) show it, and a see-through bar
     * there drew every icon twice.
     */
    var androidBarVisible = false
    var apps = 0
    var transport = Transport.WIFI

    /** 0 to 4, as Android counts them; -1 while not on Wi-Fi. */
    var wifiLevel = -1

    /** 0 to 4; -1 when there is no ready SIM. The data SIM's, for the rules below. */
    var cellLevel = -1

    /** One level per ready SIM, in slot order, as Android draws them. */
    var cellLevels: IntArray = IntArray(0)

    var bluetooth = false
    var dnd = false
    var alarm = false
    var vpn = false
    var airplane = false
    var hotspot = false
    var location = false

    /** Android's own "Mobile data" switch, on or off. */
    var mobileData = false

    /** Data moving in and out over mobile data right now. */
    var dataIn = false
    var dataOut = false

    /** "5G", "4G", "3G" and so on; empty without the phone-state permission. */
    var networkType = ""
    var cutoutRight: Float? = null

    private var level = -1
    private var charging = false
    private var ringer = AudioManager.RINGER_MODE_NORMAL

    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val bitmapPaint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    private val rect = RectF()
    private val path = Path()

    init {
        applyConfig(config)
    }

    override fun onConfigurationChanged(newConfig: android.content.res.Configuration) {
        super.onConfigurationChanged(newConfig)
        // Display size or font size moved Android's own bar: measure again.
        SystemBarMetrics.invalidate()
        invalidate()
    }

    fun applyConfig(config: OverlayConfig) {
        cfg = config
        stickers.values.forEach { it.recycle() }
        stickers.clear()
        for ((role, file) in config.files) {
            BitmapFactory.decodeFile(file)?.let { stickers[role] = it }
        }
        invalidate()
    }

    fun readBattery(intent: Intent) {
        percentShown = try {
            android.provider.Settings.System.getInt(context.contentResolver, "status_bar_show_battery_percent", 0) == 1
        } catch (_: Exception) {
            false
        }
        val l = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
        val s = intent.getIntExtra(BatteryManager.EXTRA_SCALE, 100)
        level = if (l < 0 || s <= 0) -1 else l * 100 / s
        val status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, -1)
        charging = status == BatteryManager.BATTERY_STATUS_CHARGING ||
            status == BatteryManager.BATTERY_STATUS_FULL
    }

    private class Toggles(
        val bluetooth: Boolean,
        val dnd: Boolean,
        val alarm: Boolean,
        val mobileData: Boolean,
        val airplane: Boolean,
        val location: Boolean,
    )

    private val togglesKey = Any()
    private val cellKey = Any()

    /**
     * Every on/off indicator, read when its broadcast arrives. The reads are
     * binder calls and run off the main thread (see [StatusOverlay.offMain]);
     * the view updates and redraws itself when they land.
     */
    fun readToggles() {
        StatusOverlay.offMain(togglesKey, ::togglesNow) { t ->
            bluetooth = t.bluetooth
            dnd = t.dnd
            alarm = t.alarm
            mobileData = t.mobileData
            airplane = t.airplane
            location = t.location
            invalidate()
        }
    }

    /** Background thread only. */
    private fun togglesNow(): Toggles {
        val bluetooth = bluetoothConnected()
        val filter = context.getSystemService(android.app.NotificationManager::class.java)
            ?.currentInterruptionFilter
        val dnd = filter != null && filter != android.app.NotificationManager.INTERRUPTION_FILTER_ALL &&
            filter != android.app.NotificationManager.INTERRUPTION_FILTER_UNKNOWN
        val alarm = context.getSystemService(android.app.AlarmManager::class.java)?.nextAlarmClock != null
        val mobileData = readMobileData()
        StatusOverlay.trace("cell mobileData=$mobileData level=$cellLevel transport=$transport")
        val airplane = android.provider.Settings.Global.getInt(
            context.contentResolver, android.provider.Settings.Global.AIRPLANE_MODE_ON, 0,
        ) == 1
        // Android shows no icon while location is merely switched on, only
        // while an app uses it, and no app may see that use. Never drawn.
        return Toggles(bluetooth, dnd, alarm, mobileData, airplane, location = false)
    }

    /**
     * A Bluetooth device connected, which is when Android draws the icon;
     * Bluetooth merely switched on shows nothing. Audio routes need no
     * permission and cover headsets, speakers and cars; the profile check
     * adds watches and keyboards where the connect permission is granted.
     */
    private fun bluetoothConnected(): Boolean {
        val audio = context.getSystemService(AudioManager::class.java)
        val btTypes = buildSet {
            add(android.media.AudioDeviceInfo.TYPE_BLUETOOTH_A2DP)
            add(android.media.AudioDeviceInfo.TYPE_BLUETOOTH_SCO)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                add(android.media.AudioDeviceInfo.TYPE_BLE_HEADSET)
                add(android.media.AudioDeviceInfo.TYPE_BLE_SPEAKER)
            }
        }
        val routed = audio?.getDevices(AudioManager.GET_DEVICES_OUTPUTS or AudioManager.GET_DEVICES_INPUTS)
            ?.any { it.type in btTypes } == true
        if (routed) return true
        return try {
            val adapter = context.getSystemService(android.bluetooth.BluetoothManager::class.java)?.adapter
            adapter != null && adapter.isEnabled && listOf(
                android.bluetooth.BluetoothProfile.HEADSET,
                android.bluetooth.BluetoothProfile.A2DP,
            ).any {
                @Suppress("MissingPermission")
                adapter.getProfileConnectionState(it) == android.bluetooth.BluetoothProfile.STATE_CONNECTED
            }
        } catch (_: SecurityException) {
            false
        }
    }

    /**
     * Android's "Mobile data" switch for the SIM that carries data. The
     * phone's own answer first; the settings keys (plain and per SIM, as
     * dual SIM phones store it) when the phone will not say.
     */
    private fun readMobileData(): Boolean {
        val tm = context.getSystemService(android.telephony.TelephonyManager::class.java)
        if (tm != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                return dataPhone(tm).isDataEnabled
            } catch (e: Exception) {
                StatusOverlay.trace("cell isDataEnabled failed: $e")
                // No permission on this phone: fall through to the settings.
            }
        }
        val cr = context.contentResolver
        val sub = android.telephony.SubscriptionManager.getDefaultDataSubscriptionId()
        return android.provider.Settings.Global.getInt(cr, "mobile_data$sub", -1) == 1 ||
            android.provider.Settings.Global.getInt(cr, "mobile_data", 0) == 1
    }

    /** The mobile data generation, only with READ_PHONE_STATE granted. */
    @Suppress("DEPRECATION")
    private fun readNetworkType(tm: android.telephony.TelephonyManager): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
            ContextCompat.checkSelfPermission(context, android.Manifest.permission.READ_PHONE_STATE) ==
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) {
            when (tm.dataNetworkType) {
                android.telephony.TelephonyManager.NETWORK_TYPE_NR -> "5G"
                android.telephony.TelephonyManager.NETWORK_TYPE_LTE -> "4G"
                android.telephony.TelephonyManager.NETWORK_TYPE_HSPAP,
                android.telephony.TelephonyManager.NETWORK_TYPE_HSPA,
                android.telephony.TelephonyManager.NETWORK_TYPE_HSDPA,
                android.telephony.TelephonyManager.NETWORK_TYPE_HSUPA -> "H+"
                android.telephony.TelephonyManager.NETWORK_TYPE_UMTS -> "3G"
                android.telephony.TelephonyManager.NETWORK_TYPE_EDGE -> "E"
                android.telephony.TelephonyManager.NETWORK_TYPE_GPRS -> "G"
                else -> ""
            }
        } else {
            ""
        }

    fun readRinger() {
        ringer = context.getSystemService(AudioManager::class.java)?.ringerMode
            ?: AudioManager.RINGER_MODE_NORMAL
    }

    /**
     * The SIM's bars, as Android counts them (0 to 4), or -1 with no ready
     * SIM. Read on the events the bar already receives (battery, network,
     * ringer), never on a timer. Neither call needs a permission.
     */
    fun readCell() {
        StatusOverlay.offMain(cellKey, ::cellNow) { (level, type) ->
            cellLevel = level
            if (type != null) networkType = type
            invalidate()
        }
        StatusOverlay.offMain(simsKey, ::simLevelsNow) { levels ->
            if (!levels.contentEquals(cellLevels)) {
                cellLevels = levels
                invalidate()
            }
        }
    }

    private val simsKey = Any()

    /** Every ready SIM's bars, slot order. Background only. */
    private fun simLevelsNow(): IntArray = try {
        val tm = context.getSystemService(android.telephony.TelephonyManager::class.java)
        if (tm == null || !simReady(tm) || Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            IntArray(0)
        } else {
            simPhones(context, tm).map { it.signalStrength?.level ?: 0 }.toIntArray()
        }
    } catch (_: Exception) {
        IntArray(0)
    }

    /** The bars and, when the radio answers, the generation. Background only. */
    private fun cellNow(): Pair<Int, String?> {
        var type: String? = null
        val level = try {
            val tm = context.getSystemService(android.telephony.TelephonyManager::class.java)
            val phone = tm?.let(::dataPhone)
            if (phone != null) type = readNetworkType(phone)
            when {
                tm == null || !simReady(tm) -> -1
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.P ->
                    phone?.signalStrength?.level ?: tm.signalStrength?.level ?: 0
                else -> 4
            }
        } catch (_: Exception) {
            -1
        }
        return level to type
    }

    /**
     * Dual SIM phones may leave the default subscription unset (calls set to
     * "ask every time"), and the plain TelephonyManager then reports no SIM.
     * Any ready slot counts; neither call needs a permission.
     */
    private fun simReady(tm: android.telephony.TelephonyManager): Boolean {
        if (tm.simState == android.telephony.TelephonyManager.SIM_STATE_READY) return true
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        @Suppress("DEPRECATION")
        val slots = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) tm.activeModemCount else tm.phoneCount
        return (0 until slots).any {
            tm.getSimState(it) == android.telephony.TelephonyManager.SIM_STATE_READY
        }
    }

    /** The rider's picture for the battery state, as the desktop picks it. */
    private fun riderBitmap(): Bitmap? {
        val role = when {
            charging -> "charging"
            level in 0 until 20 -> "sleepy"
            level >= 80 -> "happy"
            else -> "rider"
        }
        return stickers[role] ?: stickers["rider"]
    }

    override fun onDraw(canvas: Canvas) {
        if (alpha == 0f) return
        val w = width.toFloat()
        val h = height.toFloat()
        // An app with a light bar of its own gets dark icons, like Android's.
        val c = if (appBar?.lightBar == true) cfg.toned(DARK_INK) else cfg
        if (c.stickersOnly) {
            drawStickersOnly(canvas, w, h)
            return
        }

        val desktop = onHome && !androidBarVisible
        val seeThrough = desktop && !c.packBackground
        if (desktop && c.bgAlpha >= 0f) {
            // The person's own strength. Android's bar is hidden here, so
            // whatever is see-through shows only the wallpaper.
            shade(c.bgAlpha < 0.5f)
            val base = if (c.packBackground) c.background else Color.BLACK
            canvas.drawColor(
                (base and 0x00FFFFFF) or ((c.bgAlpha * 255).toInt() shl 24),
            )
        } else if (seeThrough) {
            // Android's own bar is hidden on the desktop (StatusRow), so
            // nothing shows through but the wallpaper.
            shade(true)
        } else {
            // Opaque, so Android's own icons underneath never show through.
            shade(false)
            canvas.drawColor(Color.BLACK)
            canvas.drawColor(appBar?.color ?: c.background)
        }

        // Android's own measurements on this phone: the row sits on its
        // centre line, between its side paddings, at its icon and clock size.
        val m = metrics
        val mid = m.mid.coerceAtMost(h - m.iconSize / 2)
        val textSize = m.clockSize

        // ── Clock ──
        textPaint.color = c.clock
        textPaint.textSize = textSize
        textPaint.typeface = clockTypeface(c)
        val time = DateFormat.format(
            if (DateFormat.is24HourFormat(context)) "HH:mm" else "h:mm",
            Calendar.getInstance(),
        ).toString()
        var x = m.padStart
        val baseline = mid - (textPaint.descent() + textPaint.ascent()) / 2
        canvas.drawText(time, x, baseline, textPaint)
        x += textPaint.measureText(time) + dp(6f)

        // ── Right side, laid out from the edge inwards, in Android's order ──
        // Only what Android itself would show right now is drawn: an icon for
        // a switch that is on but idle (Bluetooth with nothing connected,
        // mobile data while on Wi-Fi) is not.
        var right = w - m.padEnd
        val glyph = m.iconSize * SystemBarMetrics.GLYPH_INK
        val gap = dp(ICON_GAP_DP)
        val style = iconStyle(c)
        right = drawBattery(canvas, right, mid, h)
        val sims = if (cellLevels.isNotEmpty()) cellLevels else if (cellLevel >= 0) intArrayOf(cellLevel) else IntArray(0)
        if (c.showSignal && sims.isNotEmpty() && !airplane) {
            // Slot 1 sits left of slot 2, so draw from the last inwards.
            for (level in sims.reversed()) {
                right -= gap
                right = when (style) {
                    IconStyle.IOS -> drawSignalIos(canvas, right, mid, glyph, level)
                    IconStyle.HYPER, IconStyle.ONE_UI -> drawSignalHyper(canvas, right, mid, glyph, level)
                    IconStyle.AOSP -> drawSignal(canvas, right, mid, glyph, level)
                }
            }
            // Mobile data carrying the connection: its arrows and generation,
            // as Android shows them. On Wi-Fi Android hides both.
            if (transport == Transport.CELL) {
                right = drawDataArrows(canvas, right - dp(1.5f), mid, glyph)
                if (c.showNetworkType && networkType.isNotEmpty()) {
                    right = drawLabel(canvas, right - dp(1f), mid, textSize * 0.72f, networkType)
                }
            }
        }
        if (c.showWifi && transport == Transport.WIFI) {
            right -= gap
            val lvl = wifiLevel.coerceAtLeast(0)
            right = when (style) {
                IconStyle.IOS, IconStyle.ONE_UI -> drawWifiIos(canvas, right, mid, glyph, lvl)
                IconStyle.HYPER -> drawWifiHyper(canvas, right, mid, glyph, lvl)
                IconStyle.AOSP -> drawWifi(canvas, right, mid, glyph, lvl)
            }
        } else if (c.showWifi && transport == Transport.NONE && sims.isEmpty() && !airplane) {
            right -= gap
            right = drawOffline(canvas, right, mid, glyph)
        }
        // Indicators, in Android's order from the Wi-Fi inwards.
        val hidden = m.hiddenSlots
        if (c.showHotspot && hotspot && "hotspot" !in hidden) right = drawHotspot(canvas, right - gap, mid, glyph)
        if (c.showVpn && vpn && "vpn" !in hidden) right = drawVpn(canvas, right - gap, mid, glyph)
        if (c.showAirplane && airplane && "airplane" !in hidden) right = drawAirplane(canvas, right - gap, mid, glyph)
        if (c.showBluetooth && bluetooth && "bluetooth" !in hidden) right = drawBluetooth(canvas, right - gap, mid, glyph)
        if (c.showAlarm && alarm && "alarm_clock" !in hidden) right = drawAlarm(canvas, right - gap, mid, glyph)
        if (c.showDnd && dnd && "zen" !in hidden) right = drawDnd(canvas, right - gap, mid, glyph)
        if (c.showSound && ringer != AudioManager.RINGER_MODE_NORMAL && "volume" !in hidden) {
            right -= gap
            right = if (ringer == AudioManager.RINGER_MODE_VIBRATE) {
                drawVibrate(canvas, right, mid, glyph)
            } else {
                drawMute(canvas, right, mid, glyph)
            }
        }
        // Notification icons: Android's icon box, a touch inside it.
        val iconSize = m.iconSize * 0.85f
        // TEMP-PROBE: the counted notifications, debug builds only; remove after.
        if ((context.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
            textPaint.typeface = Typeface.MONOSPACE
            textPaint.textSize = dp(6.5f)
            textPaint.color = 0xFFFF3B30.toInt()
            canvas.drawText(com.mindhunter.g_launcher.system.BadgeBridge.probe.take(140), dp(4f), h - dp(1f), textPaint)
            textPaint.typeface = clockTypeface(c)
            textPaint.textSize = textSize
        }
        // ── Notification icons, clipped before the right side ──
        if (c.notifications && c.noteStyle == "badge") {
            if (apps > 0) drawBadge(canvas, c, x, mid, textSize, apps)
        } else if (c.notifications && c.noteStyle == "dot") {
            if (apps > 0) {
                paint.style = Paint.Style.FILL
                paint.color = c.ink
                canvas.drawCircle(x + dp(3f), mid, dp(2.6f), paint)
            }
        } else if (c.notifications && c.noteStyle != "none") {
            val size = iconSize
            val shown = notes.take(c.maxIcons)
            for (n in shown) {
                if (x + size > right - dp(40f)) break
                bitmapPaint.colorFilter = PorterDuffColorFilter(
                    if (c.appColours && n.color != 0) (n.color or 0xFF000000.toInt()) else c.ink,
                    PorterDuff.Mode.SRC_IN,
                )
                rect.set(x, mid - size / 2, x + size, mid + size / 2)
                canvas.drawBitmap(n.bitmap, null, rect, bitmapPaint)
                x += size + dp(6f)
            }
            bitmapPaint.colorFilter = null
            val more = apps - shown.size
            if (more > 0 && x < right - dp(40f)) {
                textPaint.typeface = Typeface.DEFAULT_BOLD
                textPaint.textSize = textSize * 0.8f
                textPaint.color = c.ink
                canvas.drawText("+$more", x, baseline, textPaint)
            }
        }

        // ── Buddy, just right of the camera ──
        if (c.showBuddy) {
            stickers["buddy"]?.let { b ->
                val size = h - dp(2f)
                val left = (cutoutRight?.plus(dp(4f)) ?: (w / 2 + dp(12f)))
                    .coerceAtMost(w - size)
                rect.set(left, h - size, left + size, h)
                canvas.drawBitmap(b, null, rect, bitmapPaint)
            }
        }
    }

    /**
     * Stickers mode: Android's own bar shows through untouched; only the
     * buddy (right of the camera) and the rider (on Android's battery) are
     * drawn, on a transparent window.
     */
    private fun drawStickersOnly(canvas: Canvas, w: Float, h: Float) {
        val c = cfg
        if (c.showBuddy) {
            stickers["buddy"]?.let { b ->
                val size = h - dp(4f)
                val left = (cutoutRight?.plus(dp(4f)) ?: (w / 2 + dp(12f))).coerceAtMost(w - size)
                rect.set(left, (h - size) / 2, left + size, (h + size) / 2)
                canvas.drawBitmap(b, null, rect, bitmapPaint)
            }
        }
        if (!c.showRider) return
        val b = riderBitmap() ?: return
        // Android's battery is the rightmost icon on every family we know;
        // its centre sits a family-specific distance in from the edge, a
        // little further when the percentage is drawn inside (One UI).
        val fromRight = when (c.family) {
            "samsung" -> if (percentShown) 30f else 22f
            "xiaomi" -> 23f
            "transsion" -> 24f
            "oppo" -> 22f
            else -> 19f
        } + c.riderNudge
        val centerX = w - dp(fromRight)
        // The rider perches on the battery's top edge and must fit inside
        // the bar's own height, so it never covers the level or the number.
        val batteryTop = metrics.mid - dp(6f)
        val size = (batteryTop + dp(4f)).coerceAtLeast(dp(12f))
        val bob = if (c.motion) bobOffset() else 0f
        val bottom = batteryTop + dp(4f) + bob
        rect.set(centerX - size / 2, bottom - size, centerX + size / 2, bottom)
        canvas.drawBitmap(b, null, rect, bitmapPaint)
        if (c.motion) postInvalidateDelayed(BOB_FRAME_MS)
    }

    /** Android's own "Show battery percentage", read when the battery changes. */
    private var percentShown = false

    /** Draws the battery ending at [right]; returns where it starts. */
    private fun drawBattery(canvas: Canvas, right: Float, mid: Float, h: Float): Float {
        val c = cfg
        val pct = level
        val fraction = if (pct < 0) 0f else pct / 100f
        val low = pct in 0 until metrics.lowLevel + 1 && !charging
        val fill = if (low) c.low else c.fill
        val label = if (pct < 0) "" else "$pct"

        if (c.battery == "ascii") {
            textPaint.typeface = Typeface.MONOSPACE
            textPaint.textSize = (h * 0.5f).coerceAtMost(dp(13f))
            textPaint.color = c.fill
            val n = (fraction * 8).toInt()
            val s = "[" + "#".repeat(n) + "-".repeat(8 - n) + "] $label%" + if (charging) "+" else ""
            val tw = textPaint.measureText(s)
            val start = right - tw
            canvas.drawText(s, start, mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
            drawRider(canvas, start + dp(20f), h)
            return start
        }

        if (c.battery == "ios") return drawBatteryIos(canvas, right, mid, h, fraction, low, label)
        if (c.battery == "ring") return drawBatteryRing(canvas, right, mid, h, fraction, fill, label)
        if (c.battery == "image") {
            stickers["battery"]?.let { return drawBatteryImage(canvas, it, right, mid, h, fraction, fill, label) }
        }

        // Android's battery: a wide pill when the number sits inside (One UI),
        // a slimmer one otherwise; both sized from the system icon box.
        val inside = c.percent == "inside" && label.isNotEmpty()
        val bh = metrics.iconSize * if (inside) 0.9f else 0.72f
        val bw = bh * if (inside) 1.6f else 1.9f
        val nub = dp(2f)
        val left = right - bw - nub
        val top = mid - bh / 2
        val capsule = c.battery == "capsule"
        val radius = if (capsule) bh / 2 else dp(4f)
        val stroke = if (c.battery == "outline") dp(1.1f) else dp(1.4f)

        // Frame and nub.
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = stroke
        paint.color = c.frame
        rect.set(left, top, left + bw, top + bh)
        canvas.drawRoundRect(rect, radius, radius, paint)
        paint.style = Paint.Style.FILL
        rect.set(left + bw, mid - bh * 0.2f, left + bw + nub, mid + bh * 0.2f)
        canvas.drawRoundRect(rect, nub, nub, paint)

        // Level.
        val pad = dp(1.8f)
        val innerL = left + pad
        val innerT = top + pad
        val innerW = bw - pad * 2
        val innerH = bh - pad * 2
        paint.color = fill
        if (c.battery == "segments") {
            val gap = dp(1.2f)
            val cell = (innerW - gap * (c.segments - 1)) / c.segments
            for (i in 0 until c.segments) {
                if ((i + 0.5f) / c.segments > fraction) break
                val l = innerL + i * (cell + gap)
                rect.set(l, innerT, l + cell, innerT + innerH)
                canvas.drawRoundRect(rect, dp(1f), dp(1f), paint)
            }
        } else {
            val thin = c.battery == "outline"
            val fh = if (thin) innerH * 0.7f else innerH
            val ft = innerT + (innerH - fh) / 2
            rect.set(innerL, ft, innerL + innerW * fraction, ft + fh)
            val r = if (capsule) fh / 2 else dp(2f)
            canvas.drawRoundRect(rect, r, r, paint)
        }

        // The number goes where the person put it; the rider stands on the
        // battery's top edge, clear of it.
        val riderOn = c.showRider && riderBitmap() != null
        val place = c.percent
        var start = left
        if (label.isNotEmpty()) {
            textPaint.typeface = Typeface.DEFAULT_BOLD
            textPaint.color = c.text
            when (place) {
                "inside" -> {
                    textPaint.textSize = bh * 0.68f
                    val tw = textPaint.measureText(label)
                    val bolt = if (charging) bh * 0.42f else 0f
                    val tx = left + (bw - tw - bolt) / 2 + bolt
                    if (charging) drawBolt(canvas, tx - bolt * 0.55f, mid, bh * 0.62f, c.text)
                    canvas.drawText(label, tx,
                        mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
                }
                "beside" -> {
                    textPaint.textSize = bh * 0.8f
                    val t = (if (charging) "+" else "") + "$label%"
                    val tw = textPaint.measureText(t)
                    start = left - dp(4f) - tw
                    canvas.drawText(t, start,
                        mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
                }
            }
        }
        if (riderOn) perchRider(canvas, left + bw / 2, top, bh)
        return start
    }

    /** The iOS battery: a faint rim and nub, a solid level, the number inside. */
    private fun drawBatteryIos(
        canvas: Canvas,
        right: Float,
        mid: Float,
        h: Float,
        fraction: Float,
        low: Boolean,
        label: String,
    ): Float {
        val c = cfg
        val bh = metrics.iconSize * 0.75f
        val bw = bh * 2.05f
        val nub = dp(2f)
        val left = right - bw - nub
        val top = mid - bh / 2
        val radius = bh * 0.32f
        paint.style = Paint.Style.FILL
        paint.color = faint(c.ink)
        rect.set(left, top, left + bw, top + bh)
        canvas.drawRoundRect(rect, radius, radius, paint)
        rect.set(left + bw + dp(0.8f), mid - bh * 0.18f, left + bw + nub, mid + bh * 0.18f)
        canvas.drawRoundRect(rect, nub, nub, paint)
        paint.color = when {
            low -> c.low
            charging -> c.fill
            else -> c.ink
        }
        rect.set(left, top, left + bw * fraction.coerceIn(0f, 1f), top + bh)
        canvas.save()
        canvas.clipRect(rect)
        rect.set(left, top, left + bw, top + bh)
        canvas.drawRoundRect(rect, radius, radius, paint)
        canvas.restore()

        val riderOn = c.showRider && riderBitmap() != null
        var start = left
        if (label.isNotEmpty() && c.percent != "none") {
            textPaint.typeface = Typeface.DEFAULT_BOLD
            if (c.percent == "beside") {
                textPaint.textSize = bh * 0.9f
                textPaint.color = c.ink
                val t = "$label%"
                start = left - dp(4f) - textPaint.measureText(t)
                canvas.drawText(t, start, mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
            } else {
                textPaint.textSize = bh * 0.74f
                // Dark on the level like iOS, light on an empty rim.
                textPaint.color = if (fraction > 0.45f) 0xFF000000.toInt() else c.ink
                val tw = textPaint.measureText(label)
                canvas.drawText(label, left + (bw - tw) / 2,
                    mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
            }
        }
        if (riderOn) perchRider(canvas, left + bw / 2, top, bh)
        return start
    }

    /**
     * The rider standing on a battery whose top edge is [batteryTop]: feet on
     * the frame, body in the room above, so the level and the number inside
     * stay fully visible and it never runs above the bar.
     */
    private fun perchRider(canvas: Canvas, centerX: Float, batteryTop: Float, bh: Float) {
        val b = riderBitmap() ?: return
        // Feet on the frame's top line, body in the room above it.
        val bottom = batteryTop + dp(1f)
        val size = (bottom - dp(1f)).coerceIn(dp(8f), dp(18f))
        val bob = if (cfg.motion) bobOffset() else 0f
        rect.set(centerX - size / 2, bottom - size + bob, centerX + size / 2, bottom + bob)
        canvas.drawBitmap(b, null, rect, bitmapPaint)
        if (cfg.motion) postInvalidateDelayed(BOB_FRAME_MS)
    }

    /** The rider, centred on [centerX] and standing on the bar's foot. */
    private fun drawRider(canvas: Canvas, centerX: Float, h: Float) {
        if (!cfg.showRider) return
        val b = riderBitmap() ?: return
        val size = h - dp(2f)
        val bob = if (cfg.motion) bobOffset() else 0f
        rect.set(centerX - size / 2, h - size + bob, centerX + size / 2, h + bob)
        canvas.drawBitmap(b, null, rect, bitmapPaint)
        // About 15 frames a second while visible; onDraw returns early at
        // alpha 0 (screen off, full screen apps, the desktop), so it stops
        // there and resumes with the next invalidate when shown again.
        if (cfg.motion) postInvalidateDelayed(BOB_FRAME_MS)
    }

    /** -1.5 to 1.5 dp on an eased 2.8 s cycle. */
    private fun bobOffset(): Float {
        val t = (android.os.SystemClock.uptimeMillis() % BOB_PERIOD_MS) / BOB_PERIOD_MS.toFloat()
        val wave = (1 - kotlin.math.cos(t * 2 * Math.PI).toFloat()) / 2
        return dp(-1.5f + 3f * wave)
    }

    /**
     * Android's Wi-Fi fan: the whole fan faint, the reached level solid, so
     * strength reads at a glance exactly as in the system bar.
     */
    private fun drawWifi(canvas: Canvas, right: Float, mid: Float, size: Float, level: Int): Float {
        val w = size * 1.15f
        val left = right - w
        val cx = left + w / 2
        val bottom = mid + size * 0.45f
        val radius = size * 0.95f
        paint.style = Paint.Style.FILL
        fun fan(r: Float, color: Int) {
            paint.color = color
            path.reset()
            path.moveTo(cx, bottom)
            rect.set(cx - r, bottom - r, cx + r, bottom + r)
            path.arcTo(rect, 225f, 90f)
            path.close()
            canvas.drawPath(path, paint)
        }
        fan(radius, faint(cfg.ink))
        // Level 4 is the whole fan; each step down trims a band off the top.
        if (level > 0) fan(radius * (0.35f + 0.65f * level / 4f), cfg.ink)
        return left
    }

    /** Android's SIM signal: a rising wedge, faint behind, solid to the level. */
    private fun drawSignal(canvas: Canvas, right: Float, mid: Float, size: Float, level: Int): Float {
        val left = right - size
        val bottom = mid + size / 2
        val top = mid - size / 2
        paint.style = Paint.Style.FILL
        fun wedge(toX: Float, color: Int) {
            paint.color = color
            path.reset()
            path.moveTo(left, bottom)
            path.lineTo(toX, bottom)
            path.lineTo(toX, bottom - (bottom - top) * (toX - left) / size)
            path.close()
            canvas.drawPath(path, paint)
        }
        wedge(right, faint(cfg.ink))
        if (level > 0) wedge(left + size * level / 4f, cfg.ink)
        return left
    }

    /** iOS Wi-Fi: three stroked arcs over a dot, unreached arcs faint. */
    private fun drawWifiIos(canvas: Canvas, right: Float, mid: Float, size: Float, level: Int): Float {
        val w = size * 1.2f
        val left = right - w
        val cx = left + w / 2
        val bottom = mid + size * 0.42f
        val stroke = size * 0.15f
        paint.style = Paint.Style.FILL
        paint.color = if (level > 0) cfg.ink else faint(cfg.ink)
        canvas.drawCircle(cx, bottom - stroke / 2, stroke * 0.75f, paint)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = stroke
        paint.strokeCap = Paint.Cap.ROUND
        for (i in 1..3) {
            val r = size * (0.32f + 0.28f * (i - 1))
            // Levels 0 to 4 over three arcs: 2 lights the first, 3 two, 4 all.
            paint.color = if (level >= i + 1) cfg.ink else faint(cfg.ink)
            rect.set(cx - r, bottom - r, cx + r, bottom + r)
            canvas.drawArc(rect, 225f, 90f, false, paint)
        }
        paint.strokeCap = Paint.Cap.BUTT
        return left
    }

    /** iOS signal: four rounded bars, rising, unreached ones faint. */
    private fun drawSignalIos(canvas: Canvas, right: Float, mid: Float, size: Float, level: Int): Float {
        val w = size * 1.1f
        val left = right - w
        val bar = w / 5.5f
        val gap = (w - bar * 4) / 3
        val bottom = mid + size * 0.42f
        paint.style = Paint.Style.FILL
        for (i in 0 until 4) {
            val bh = size * (0.3f + 0.2f * i)
            val l = left + i * (bar + gap)
            paint.color = if (level > i) cfg.ink else faint(cfg.ink)
            rect.set(l, bottom - bh, l + bar, bottom)
            canvas.drawRoundRect(rect, bar / 2, bar / 2, paint)
        }
        return left
    }

    /** No network at all: a small crossed circle, as Android shows offline. */
    private fun drawOffline(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val left = right - size
        paint.color = cfg.ink
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = dp(1.4f)
        canvas.drawCircle(left + size / 2, mid, size * 0.4f, paint)
        canvas.drawLine(left + size * 0.2f, mid + size * 0.3f, right - size * 0.2f, mid - size * 0.3f, paint)
        return left
    }

    /** Vibrate mode: the phone with a buzz either side. */
    private fun drawVibrate(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val left = right - size
        val cx = left + size / 2
        paint.color = cfg.ink
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = dp(1.3f)
        rect.set(cx - size * 0.2f, mid - size * 0.4f, cx + size * 0.2f, mid + size * 0.4f)
        canvas.drawRoundRect(rect, dp(1.5f), dp(1.5f), paint)
        for (side in intArrayOf(-1, 1)) {
            val x1 = cx + side * size * 0.34f
            val x2 = cx + side * size * 0.48f
            canvas.drawLine(x1, mid - size * 0.25f, x1, mid + size * 0.25f, paint)
            canvas.drawLine(x2, mid - size * 0.15f, x2, mid + size * 0.15f, paint)
        }
        return left
    }

    private fun faint(color: Int) = (color and 0x00FFFFFF) or 0x4D000000

    /** Android's charging bolt, [size] tall, centred on [cx]. */
    private fun drawBolt(canvas: Canvas, cx: Float, mid: Float, size: Float, color: Int) {
        val w = size * 0.6f
        val top = mid - size / 2
        paint.style = Paint.Style.FILL
        paint.color = color
        path.reset()
        path.moveTo(cx + w * 0.15f, top)
        path.lineTo(cx - w / 2, top + size * 0.58f)
        path.lineTo(cx - w * 0.02f, top + size * 0.58f)
        path.lineTo(cx - w * 0.15f, top + size)
        path.lineTo(cx + w / 2, top + size * 0.42f)
        path.lineTo(cx + w * 0.02f, top + size * 0.42f)
        path.close()
        canvas.drawPath(path, paint)
    }

    /**
     * The launcher's badge, drawn after the clock with the number of apps
     * waiting. Same shapes as the icon badges (BadgeMark in app_icon.dart).
     */
    private fun drawBadge(canvas: Canvas, c: OverlayConfig, left: Float, mid: Float, textSize: Float, count: Int) {
        val alpha = (c.badgeAlpha * 255).toInt()
        val fill = c.badgeColor or 0xFF000000.toInt()
        val lum = Color.luminance(fill)
        val ink = if (lum > 0.5f) 0xFF12080D.toInt() else Color.WHITE
        val label = if (count > 99) "99+" else count.toString()
        val h = textSize * 1.15f
        paint.clearShadowLayer()
        paint.style = Paint.Style.FILL
        textPaint.typeface = Typeface.DEFAULT_BOLD
        textPaint.textSize = h * 0.62f
        textPaint.clearShadowLayer()
        val tw = textPaint.measureText(label)
        val base = mid - (textPaint.descent() + textPaint.ascent()) / 2
        fun number(color: Int, cx: Float) {
            textPaint.color = color
            textPaint.alpha = alpha
            canvas.drawText(label, cx - tw / 2, base, textPaint)
        }
        paint.color = fill
        paint.alpha = alpha
        when (c.badgeStyle) {
            "dot" -> canvas.drawCircle(left + h * 0.3f, mid, h * 0.3f, paint)
            "glow" -> {
                paint.setShadowLayer(h * 0.35f, 0f, 0f, fill)
                canvas.drawCircle(left + h * 0.3f, mid, h * 0.26f, paint)
                paint.clearShadowLayer()
            }
            "underline" -> {
                val w = h * (0.7f + 0.3f * count.coerceIn(1, 3))
                rect.set(left, mid - h * 0.1f, left + w, mid + h * 0.1f)
                canvas.drawRoundRect(rect, h, h, paint)
            }
            "ring" -> {
                paint.style = Paint.Style.STROKE
                paint.strokeWidth = h * 0.11f
                val r = maxOf(h / 2, tw / 2 + h * 0.22f)
                canvas.drawCircle(left + r, mid, r - paint.strokeWidth / 2, paint)
                number(fill, left + r)
            }
            "corner" -> {
                val w = maxOf(h, tw + h * 0.5f)
                rect.set(left, mid - h / 2, left + w, mid + h / 2)
                val rr = h * 0.5f
                path.reset()
                path.addRoundRect(rect, floatArrayOf(rr * 0.3f, rr * 0.3f, rr, rr, rr * 0.3f, rr * 0.3f, rr, rr), Path.Direction.CW)
                canvas.drawPath(path, paint)
                number(ink, left + w / 2)
            }
            "pill" -> {
                val w = maxOf(h * 1.6f, tw + h * 0.8f)
                rect.set(left, mid - h * 0.42f, left + w, mid + h * 0.42f)
                canvas.drawRoundRect(rect, h, h, paint)
                number(ink, left + w / 2)
            }
            else -> {
                val w = maxOf(h, tw + h * 0.45f)
                rect.set(left, mid - h / 2, left + w, mid + h / 2)
                canvas.drawRoundRect(rect, h, h, paint)
                number(ink, left + w / 2)
            }
        }
        paint.alpha = 255
        textPaint.alpha = 255
    }

    /** The clock's typeface from the person's font and weight, else the pack's. */
    private fun clockTypeface(c: OverlayConfig): Typeface {
        val family = when (c.clockFont) {
            "mono" -> Typeface.MONOSPACE
            "condensed" -> Typeface.create("sans-serif-condensed", Typeface.NORMAL)
            "serif" -> Typeface.SERIF
            "system" -> Typeface.DEFAULT
            else -> if (c.clockMono) Typeface.MONOSPACE else Typeface.DEFAULT
        }
        val weight = when (c.clockWeight) {
            "light" -> 300
            "regular" -> 400
            "bold" -> 700
            else -> if (c.clockBold || c.ios) 700 else if (c.hyperos) 500 else 400
        }
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            Typeface.create(family, weight, false)
        } else {
            Typeface.create(family, if (weight >= 600) Typeface.BOLD else Typeface.NORMAL)
        }
    }

    /** A short bold label such as 5G, ending at [right]. */
    private fun drawLabel(canvas: Canvas, right: Float, mid: Float, size: Float, text: String): Float {
        textPaint.typeface = Typeface.DEFAULT_BOLD
        textPaint.textSize = size
        textPaint.color = cfg.ink
        val w = textPaint.measureText(text)
        canvas.drawText(text, right - w, mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
        return right - w
    }

    /** HyperOS Wi-Fi: a solid wedge and two solid bands, unreached ones faint. */
    private fun drawWifiHyper(canvas: Canvas, right: Float, mid: Float, size: Float, level: Int): Float {
        val w = size * 1.2f
        val left = right - w
        val cx = left + w / 2
        val bottom = mid + size * 0.45f
        val band = size * 0.2f
        paint.style = Paint.Style.FILL
        paint.color = if (level > 0) cfg.ink else faint(cfg.ink)
        path.reset()
        path.moveTo(cx, bottom)
        rect.set(cx - band * 1.3f, bottom - band * 1.3f, cx + band * 1.3f, bottom + band * 1.3f)
        path.arcTo(rect, 225f, 90f)
        path.close()
        canvas.drawPath(path, paint)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = band
        paint.strokeCap = Paint.Cap.BUTT
        for (i in 1..2) {
            val r = band * 1.3f + band * (0.4f + 1.4f * i) - band / 2
            paint.color = if (level >= i + 2) cfg.ink else faint(cfg.ink)
            rect.set(cx - r, bottom - r, cx + r, bottom + r)
            canvas.drawArc(rect, 225f, 90f, false, paint)
        }
        paint.style = Paint.Style.FILL
        return left
    }

    /** HyperOS signal: four slim square-topped bars, unreached ones faint. */
    private fun drawSignalHyper(canvas: Canvas, right: Float, mid: Float, size: Float, level: Int): Float {
        val w = size * 1.05f
        val left = right - w
        val bar = w / 6.2f
        val gap = (w - bar * 4) / 3
        val bottom = mid + size * 0.45f
        paint.style = Paint.Style.FILL
        for (i in 0 until 4) {
            val bh = size * (0.25f + 0.25f * i)
            val l = left + i * (bar + gap)
            paint.color = if (level > i) cfg.ink else faint(cfg.ink)
            rect.set(l, bottom - bh, l + bar, bottom)
            canvas.drawRoundRect(rect, bar * 0.25f, bar * 0.25f, paint)
        }
        return left
    }

    /** A ring that fills clockwise, the number inside. */
    private fun drawBatteryRing(
        canvas: Canvas, right: Float, mid: Float, h: Float, fraction: Float, fill: Int, label: String,
    ): Float {
        val d = (h * 0.66f).coerceAtMost(dp(18f))
        val left = right - d
        val stroke = d * 0.13f
        rect.set(left + stroke / 2, mid - d / 2 + stroke / 2, right - stroke / 2, mid + d / 2 - stroke / 2)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = stroke
        paint.strokeCap = Paint.Cap.ROUND
        paint.color = faint(cfg.frame)
        canvas.drawArc(rect, 0f, 360f, false, paint)
        paint.color = fill
        canvas.drawArc(rect, -90f, 360f * fraction.coerceIn(0f, 1f), false, paint)
        paint.strokeCap = Paint.Cap.BUTT
        paint.style = Paint.Style.FILL
        if (label.isNotEmpty() && cfg.percent != "none") {
            textPaint.typeface = Typeface.DEFAULT_BOLD
            textPaint.textSize = d * 0.42f
            textPaint.color = cfg.text
            val tw = textPaint.measureText(label)
            canvas.drawText(label, left + (d - tw) / 2, mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
        }
        if (cfg.showRider && riderBitmap() != null) perchRider(canvas, left + d / 2, mid - d / 2, d)
        return left
    }

    /** The pack's own battery picture, with the level drawn inside its frame. */
    private fun drawBatteryImage(
        canvas: Canvas, frame: Bitmap, right: Float, mid: Float, h: Float, fraction: Float, fill: Int, label: String,
    ): Float {
        val bh = (h * 0.6f).coerceAtMost(dp(16f))
        val bw = bh * frame.width / frame.height.coerceAtLeast(1)
        val left = right - bw
        val top = mid - bh / 2
        // Level first, inset so the frame's own outline covers its edges.
        val inset = bh * 0.2f
        paint.style = Paint.Style.FILL
        paint.color = fill
        rect.set(left + inset, top + inset, left + inset + (bw - inset * 2.6f) * fraction.coerceIn(0f, 1f), top + bh - inset)
        canvas.drawRoundRect(rect, inset * 0.5f, inset * 0.5f, paint)
        rect.set(left, top, right, top + bh)
        canvas.drawBitmap(frame, null, rect, bitmapPaint)
        var start = left
        if (label.isNotEmpty() && cfg.percent != "none") {
            textPaint.typeface = Typeface.DEFAULT_BOLD
            textPaint.textSize = bh * 0.8f
            textPaint.color = cfg.text
            val t = "$label%"
            start = left - dp(4f) - textPaint.measureText(t)
            canvas.drawText(t, start, mid - (textPaint.descent() + textPaint.ascent()) / 2, textPaint)
        }
        if (cfg.showRider && riderBitmap() != null) perchRider(canvas, left + bw / 2, top, bh)
        return start
    }

    /** Two small arrows, up and down; each lit while data moves that way. */
    private fun drawDataArrows(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val w = size * 0.55f
        val left = right - w
        val h = size * 0.42f
        paint.style = Paint.Style.FILL
        fun arrow(x: Float, up: Boolean, lit: Boolean) {
            paint.color = if (lit) cfg.ink else faint(cfg.ink)
            path.reset()
            if (up) {
                path.moveTo(x, mid - h); path.lineTo(x + w * 0.22f, mid - h * 0.35f); path.lineTo(x - w * 0.22f, mid - h * 0.35f)
            } else {
                path.moveTo(x, mid + h); path.lineTo(x + w * 0.22f, mid + h * 0.35f); path.lineTo(x - w * 0.22f, mid + h * 0.35f)
            }
            path.close()
            canvas.drawPath(path, paint)
            rect.set(x - w * 0.07f, if (up) mid - h * 0.4f else mid, x + w * 0.07f, if (up) mid else mid + h * 0.4f)
            canvas.drawRect(rect, paint)
        }
        arrow(left + w * 0.28f, true, dataOut)
        arrow(left + w * 0.72f, false, dataIn)
        return left
    }

    // ── Indicators: glyphs in the bar's ink, [size] tall, ending at [right]. ──

    private fun strokeInk(width: Float) {
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = width
        paint.strokeCap = Paint.Cap.ROUND
        paint.strokeJoin = Paint.Join.ROUND
        paint.color = cfg.ink
    }

    private fun drawBluetooth(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val w = size * 0.6f
        val left = right - w
        val top = mid - size / 2
        strokeInk(size * 0.1f)
        path.reset()
        path.moveTo(left, top + size * 0.28f)
        path.lineTo(right, top + size * 0.68f)
        path.lineTo(left + w / 2, top + size * 0.95f)
        path.lineTo(left + w / 2, top + size * 0.05f)
        path.lineTo(right, top + size * 0.32f)
        path.lineTo(left, top + size * 0.72f)
        canvas.drawPath(path, paint)
        paint.style = Paint.Style.FILL
        return left
    }

    private fun drawDnd(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val r = size * 0.45f
        val cx = right - r
        strokeInk(size * 0.1f)
        canvas.drawCircle(cx, mid, r - paint.strokeWidth / 2, paint)
        canvas.drawLine(cx - r * 0.45f, mid, cx + r * 0.45f, mid, paint)
        paint.style = Paint.Style.FILL
        return right - r * 2
    }

    private fun drawAlarm(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val r = size * 0.38f
        val cx = right - size * 0.5f
        val cy = mid + size * 0.05f
        strokeInk(size * 0.1f)
        canvas.drawCircle(cx, cy, r, paint)
        canvas.drawLine(cx, cy, cx, cy - r * 0.55f, paint)
        canvas.drawLine(cx, cy, cx + r * 0.45f, cy + r * 0.2f, paint)
        canvas.drawLine(cx - r * 1.05f, cy - r * 0.85f, cx - r * 0.55f, cy - r * 1.25f, paint)
        canvas.drawLine(cx + r * 1.05f, cy - r * 0.85f, cx + r * 0.55f, cy - r * 1.25f, paint)
        paint.style = Paint.Style.FILL
        return right - size
    }

    private fun drawVpn(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val w = size * 1.05f
        val left = right - w
        val r = size * 0.24f
        strokeInk(size * 0.11f)
        canvas.drawCircle(left + r + paint.strokeWidth, mid, r, paint)
        canvas.drawLine(left + r * 2 + paint.strokeWidth, mid, right, mid, paint)
        canvas.drawLine(right - size * 0.12f, mid, right - size * 0.12f, mid + size * 0.24f, paint)
        canvas.drawLine(right - size * 0.34f, mid, right - size * 0.34f, mid + size * 0.18f, paint)
        paint.style = Paint.Style.FILL
        return left
    }

    private fun drawAirplane(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val left = right - size
        val cx = left + size / 2
        val top = mid - size / 2
        paint.style = Paint.Style.FILL
        paint.color = cfg.ink
        path.reset()
        path.moveTo(cx, top)
        path.lineTo(cx + size * 0.07f, top + size * 0.35f)
        path.lineTo(right, top + size * 0.58f)
        path.lineTo(right, top + size * 0.68f)
        path.lineTo(cx + size * 0.07f, top + size * 0.56f)
        path.lineTo(cx + size * 0.06f, top + size * 0.82f)
        path.lineTo(cx + size * 0.2f, top + size * 0.93f)
        path.lineTo(cx + size * 0.2f, top + size)
        path.lineTo(cx, top + size * 0.95f)
        path.lineTo(cx - size * 0.2f, top + size)
        path.lineTo(cx - size * 0.2f, top + size * 0.93f)
        path.lineTo(cx - size * 0.06f, top + size * 0.82f)
        path.lineTo(cx - size * 0.07f, top + size * 0.56f)
        path.lineTo(left, top + size * 0.68f)
        path.lineTo(left, top + size * 0.58f)
        path.lineTo(cx - size * 0.07f, top + size * 0.35f)
        path.close()
        canvas.drawPath(path, paint)
        return left
    }

    private fun drawHotspot(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val left = right - size
        val cx = left + size / 2
        val cy = mid + size * 0.05f
        paint.style = Paint.Style.FILL
        paint.color = cfg.ink
        canvas.drawCircle(cx, cy, size * 0.1f, paint)
        strokeInk(size * 0.09f)
        for (r in floatArrayOf(size * 0.26f, size * 0.44f)) {
            rect.set(cx - r, cy - r, cx + r, cy + r)
            canvas.drawArc(rect, 200f, 140f, false, paint)
        }
        paint.style = Paint.Style.FILL
        return left
    }

    /** The Flutter bar's wallpaper shadow, so both drawings read the same. */
    private fun shade(on: Boolean) {
        val r = if (on) dp(1.5f) else 0f
        val col = 0x66000000
        paint.setShadowLayer(r, 0f, 0f, col)
        textPaint.setShadowLayer(r, 0f, 0f, col)
    }

    private fun drawMute(canvas: Canvas, right: Float, mid: Float, size: Float): Float {
        val left = right - size
        paint.color = cfg.ink
        paint.style = Paint.Style.FILL
        path.reset()
        path.moveTo(left, mid - size * 0.18f)
        path.lineTo(left + size * 0.25f, mid - size * 0.18f)
        path.lineTo(left + size * 0.55f, mid - size * 0.42f)
        path.lineTo(left + size * 0.55f, mid + size * 0.42f)
        path.lineTo(left + size * 0.25f, mid + size * 0.18f)
        path.lineTo(left, mid + size * 0.18f)
        path.close()
        canvas.drawPath(path, paint)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = dp(1.3f)
        canvas.drawLine(left + size * 0.68f, mid - size * 0.18f, right, mid + size * 0.18f, paint)
        canvas.drawLine(left + size * 0.68f, mid + size * 0.18f, right, mid - size * 0.18f, paint)
        return left
    }
}
