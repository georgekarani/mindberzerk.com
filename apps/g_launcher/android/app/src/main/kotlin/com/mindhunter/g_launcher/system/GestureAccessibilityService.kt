package com.mindhunter.g_launcher.system

import com.mindhunter.g_launcher.status.StatusOverlay
import android.accessibilityservice.AccessibilityService
import android.os.Build
import android.view.accessibility.AccessibilityEvent

/**
 * The ONLY way a launcher can pull down the notification shade or lock the
 * screen. Android provides no other API — not for third parties.
 *
 * This service reads no screen content (no canRetrieveWindowContent). It
 * receives window-change events only while the status bar is drawn over
 * other apps, and reads only which app's window is in front. It exists purely as a handle for
 * performGlobalAction. That restraint is not cosmetic: the config file is what
 * the OS shows the user, and it is what makes the permission prompt honest.
 *
 * It is still the single biggest "do you trust this app" moment we ask for, so
 * it stays strictly opt-in and every gesture that needs it degrades to a no-op
 * when it is off — never a crash, never a nag.
 */
class GestureAccessibilityService : AccessibilityService() {

    companion object {
        /**
         * Set on connect, cleared on destroy. The host API reaches through this
         * to fire global actions.
         */
        @Volatile
        var instance: GestureAccessibilityService? = null
            private set

        const val ACTION_NOTIFICATIONS = "notifications"
        const val ACTION_QUICK_SETTINGS = "quickSettings"
        const val ACTION_LOCK_SCREEN = "lockScreen"
        const val ACTION_RECENTS = "recents"
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        // The sticker bar over other apps draws through this service, and only
        // when the person turned it on in Settings › Status bar.
        StatusOverlay.attach(this)
        // Just switched on from the guide: back to the launcher.
        PermissionGuide.onGranted(this, PermissionGuide.ACCESSIBILITY)
    }

    override fun onUnbind(intent: android.content.Intent?): Boolean {
        StatusOverlay.detach()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        StatusOverlay.detach()
        instance = null
        super.onDestroy()
    }

    /** Returns false when the action is unsupported on this OS version. */
    fun perform(action: String): Boolean = when (action) {
        ACTION_NOTIFICATIONS -> performGlobalAction(GLOBAL_ACTION_NOTIFICATIONS)
        ACTION_QUICK_SETTINGS -> performGlobalAction(GLOBAL_ACTION_QUICK_SETTINGS)
        ACTION_RECENTS -> performGlobalAction(GLOBAL_ACTION_RECENTS)
        ACTION_LOCK_SCREEN ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                performGlobalAction(GLOBAL_ACTION_LOCK_SCREEN)
            } else {
                false
            }
        else -> false
    }

    /**
     * Window changes only, and only while the status bar is drawn over other
     * apps (StatusOverlay subscribes and unsubscribes at run time; the XML
     * config declares no events). Only the package and class names are read,
     * never the window's content.
     */
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        event ?: return
        val pkg = event.packageName?.toString() ?: return
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            // Only subscribed while the bar waits out System UI.
            StatusOverlay.onAppActivity(pkg)
            return
        }
        val cls = event.className?.toString()
        if (debuggable) {
            val title = event.text?.joinToString(" ")?.take(40)
            android.util.Log.d("GStatusWin", "window pkg=$pkg cls=$cls title=$title")
            StatusOverlay.noteEvent("${pkg.substringAfterLast('.')}/${cls?.substringAfterLast('.')} '$title'")
        }
        StatusOverlay.onWindow(pkg, cls)
    }

    /** Debug builds log window changes, to map each phone's System UI. */
    private val debuggable by lazy {
        (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0
    }

    // Required override.
    override fun onInterrupt() = Unit
}
