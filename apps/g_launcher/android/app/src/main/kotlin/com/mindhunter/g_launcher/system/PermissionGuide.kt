package com.mindhunter.g_launcher.system

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Toast
import com.mindhunter.g_launcher.LauncherActivity

/**
 * Takes the person to the exact switch a permission lives behind, and back.
 *
 * ─── AS CLOSE TO THE SWITCH AS ANDROID ALLOWS ──────────────────────────────
 *
 * Notification access has a public page for one app's own switch (Android
 * 11+). Accessibility does not: its details page is signature-only. The list
 * page is opened with the "fragment args key" extras that Settings uses to
 * scroll to and highlight a row, which AOSP and One UI honour on the top
 * level and other skins ignore harmlessly. A toast names the next tap as the
 * page opens, so the step is on screen where the person is looking.
 *
 * ─── AND STRAIGHT BACK ─────────────────────────────────────────────────────
 *
 * [markPending] remembers which guide is open. When the matching service
 * connects (the person flipped the switch), [onGranted] brings the launcher
 * back to the front, so nobody has to find their way out of Settings. A
 * service the system has bound may start an Activity from the background.
 */
object PermissionGuide {

    const val ACCESSIBILITY = "accessibility"
    const val NOTIFICATIONS = "notifications"

    private const val PREFS = "permission_guide"
    private const val KEY_KIND = "pending"
    private const val KEY_AT = "pendingAt"

    /** A guide left open longer than this no longer pulls the person back. */
    private const val PENDING_MS = 10 * 60 * 1000L

    /** Facts the Dart side picks the right steps with. */
    fun device(): Map<String, Any> = mapOf(
        "manufacturer" to Build.MANUFACTURER.lowercase(),
        "brand" to Build.BRAND.lowercase(),
        "sdk" to Build.VERSION.SDK_INT,
    )

    /** Opens the page for [kind] with the first step as a toast. */
    fun open(context: Context, kind: String, hint: String?): Boolean {
        markPending(context, kind)
        val ok = when (kind) {
            ACCESSIBILITY -> start(context, accessibilityIntent(context))
            NOTIFICATIONS -> start(context, notificationIntent(context)) ||
                start(context, Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
            else -> false
        }
        if (ok && !hint.isNullOrBlank()) {
            Toast.makeText(context.applicationContext, hint, Toast.LENGTH_LONG).show()
        }
        return ok || start(context, Intent(Settings.ACTION_SETTINGS))
    }

    /** From a service that just connected: return to the launcher if a guide is open. */
    fun onGranted(context: Context, kind: String) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val pending = prefs.getString(KEY_KIND, null)
        val at = prefs.getLong(KEY_AT, 0L)
        if (pending != kind || System.currentTimeMillis() - at > PENDING_MS) return
        prefs.edit().remove(KEY_KIND).remove(KEY_AT).apply()
        start(
            context,
            Intent(context, LauncherActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_REORDER_TO_FRONT),
        )
    }

    private fun markPending(context: Context, kind: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_KIND, kind)
            .putLong(KEY_AT, System.currentTimeMillis())
            .apply()
    }

    private fun accessibilityIntent(context: Context): Intent {
        val key = ComponentName(context, GestureAccessibilityService::class.java)
            .flattenToString()
        return Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
            putExtra(":settings:fragment_args_key", key)
            putExtra(":settings:show_fragment_args", Bundle().apply {
                putString(":settings:fragment_args_key", key)
            })
        }
    }

    private fun notificationIntent(context: Context): Intent {
        val component = ComponentName(context, NotificationBadgeService::class.java)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS).putExtra(
                Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
                component.flattenToString(),
            )
        } else {
            Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
        }
    }

    private fun start(context: Context, intent: Intent): Boolean = try {
        context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: Exception) {
        false
    }
}
