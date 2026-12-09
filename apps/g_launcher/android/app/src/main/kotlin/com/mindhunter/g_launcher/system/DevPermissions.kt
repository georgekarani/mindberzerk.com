package com.mindhunter.g_launcher.system

import android.Manifest
import android.content.ComponentName
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.provider.Settings
import android.util.Log

/**
 * DEVELOPMENT ONLY: puts G Launcher's accessibility service and notification
 * listener back on after Android Studio force-stops the app.
 *
 * Android removes a force-stopped package's accessibility service from the
 * enabled list, and every Stop or Run in Android Studio force-stops, so each
 * native rebuild switched gestures off. Writing the secure settings needs
 * WRITE_SECURE_SETTINGS, which is declared ONLY in the debug manifest
 * (src/debug) and granted once by hand over adb:
 *
 *     adb shell pm grant com.mindhunter.g_launcher android.permission.WRITE_SECURE_SETTINGS
 *
 * In a release build the permission is never declared, so the check below
 * fails and this does nothing. It also does nothing in a debug build until
 * that grant, and it only ever re-adds services the developer already chose.
 */
object DevPermissions {

    private const val TAG = "GDevPermissions"

    fun restore(context: Context) {
        val debuggable = (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!debuggable) return
        if (context.checkSelfPermission(Manifest.permission.WRITE_SECURE_SETTINGS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        try {
            val accessibility = ComponentName(context, GestureAccessibilityService::class.java)
            if (add(context, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES, accessibility)) {
                Settings.Secure.putInt(context.contentResolver, Settings.Secure.ACCESSIBILITY_ENABLED, 1)
                Log.i(TAG, "re-enabled the gestures service after a force stop")
            }
            val listener = ComponentName(context, NotificationBadgeService::class.java)
            if (add(context, "enabled_notification_listeners", listener)) {
                Log.i(TAG, "re-enabled notification access after a force stop")
            }
        } catch (e: SecurityException) {
            Log.w(TAG, "could not restore dev permissions", e)
        }
    }

    /**
     * Debug builds with the grant: if notification access is on but Android
     * has not bound the listener a moment after start (Samsung after a force
     * stop ignores requestRebind), toggle it off and on, as a person would in
     * Settings, which makes Android bind it fresh.
     */
    fun rebindListenerIfStuck(context: Context) {
        val debuggable = (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!debuggable) return
        if (context.checkSelfPermission(Manifest.permission.WRITE_SECURE_SETTINGS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val main = android.os.Handler(android.os.Looper.getMainLooper())
        main.postDelayed({
            if (BadgeBridge.bound || !BadgeBridge.isEnabled(context)) return@postDelayed
            try {
                val cr = context.contentResolver
                val key = "enabled_notification_listeners"
                val me = ComponentName(context, NotificationBadgeService::class.java)
                val others = Settings.Secure.getString(cr, key).orEmpty().split(':')
                    .filter { it.isNotBlank() && ComponentName.unflattenFromString(it) != me }
                Settings.Secure.putString(cr, key, others.joinToString(":"))
                main.postDelayed({
                    add(context, key, me)
                    Log.i(TAG, "toggled notification access to rebind the listener")
                }, 600)
            } catch (e: SecurityException) {
                Log.w(TAG, "could not toggle notification access", e)
            }
        }, 2500)
    }

    /** Adds [component] to a colon-separated secure list; true when it changed. */
    private fun add(context: Context, key: String, component: ComponentName): Boolean {
        val cr = context.contentResolver
        val flat = component.flattenToString()
        val current = Settings.Secure.getString(cr, key).orEmpty()
        val entries = current.split(':').filter { it.isNotBlank() }
        if (entries.any { ComponentName.unflattenFromString(it) == component }) return false
        Settings.Secure.putString(cr, key, (entries + flat).joinToString(":"))
        return true
    }
}
