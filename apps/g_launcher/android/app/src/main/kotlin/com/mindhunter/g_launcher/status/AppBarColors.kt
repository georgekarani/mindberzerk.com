package com.mindhunter.g_launcher.status

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Color
import android.util.LruCache

/**
 * The status bar colour an app asks for, read from its own theme.
 *
 * Super Status Bar style apps match each app's colour; without root or
 * screen capture the honest source is the app's declared theme: the
 * activity's `android:statusBarColor`, else `colorPrimaryDark`, and
 * `windowLightStatusBar` for dark icons. Apps that paint their bar at run
 * time differ from their theme; those fall back to the pack's colour, which
 * is never worse than today.
 *
 * Results are cached per activity, so the theme is resolved once, off the
 * draw path.
 */
internal object AppBarColors {

    /** [color] is opaque ARGB; [lightBar] means the app wants dark icons. */
    data class BarColor(val color: Int, val lightBar: Boolean)

    private val cache = LruCache<String, Any>(64)
    private val NONE = Any()

    fun resolve(context: Context, pkg: String, cls: String?): BarColor? {
        val key = "$pkg/${cls.orEmpty()}"
        cache.get(key)?.let { return if (it === NONE) null else it as BarColor }
        val found = try {
            read(context, pkg, cls)
        } catch (_: Exception) {
            null
        }
        cache.put(key, found ?: NONE)
        return found
    }

    private fun read(context: Context, pkg: String, cls: String?): BarColor? {
        val pm = context.packageManager
        // Window state events name the window's class, which for an app is
        // usually its activity. Anything else (a dialog, a view) falls back to
        // the application's theme.
        val theme = cls?.takeIf { it.contains('.') }?.let { c ->
            try {
                pm.getActivityInfo(ComponentName(pkg, c), 0).themeResource
            } catch (_: PackageManager.NameNotFoundException) {
                null
            }
        }?.takeIf { it != 0 } ?: pm.getApplicationInfo(pkg, 0).theme
        if (theme == 0) return null

        val appContext = context.createPackageContext(pkg, Context.CONTEXT_IGNORE_SECURITY)
        appContext.setTheme(theme)
        val attrs = intArrayOf(
            android.R.attr.statusBarColor,
            android.R.attr.colorPrimaryDark,
            android.R.attr.windowLightStatusBar,
            android.R.attr.windowTranslucentStatus,
        )
        val a = appContext.theme.obtainStyledAttributes(attrs)
        try {
            val bar = a.getColor(0, Color.TRANSPARENT)
            val primaryDark = a.getColor(1, Color.TRANSPARENT)
            val light = a.getBoolean(2, false)
            val translucent = a.getBoolean(3, false)
            // A transparent or translucent bar means the app draws under it
            // (edge to edge); its colour is unknowable here.
            val color = when {
                translucent -> return null
                Color.alpha(bar) == 255 -> bar
                Color.alpha(primaryDark) == 255 -> primaryDark
                else -> return null
            }
            return BarColor(color, light)
        } finally {
            a.recycle()
        }
    }
}
