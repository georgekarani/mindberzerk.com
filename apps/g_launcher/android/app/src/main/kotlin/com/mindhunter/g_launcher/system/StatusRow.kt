package com.mindhunter.g_launcher.system

import com.mindhunter.g_launcher.cdn.CdnClient
import com.mindhunter.g_launcher.cdn.CdnConfig
import com.mindhunter.g_launcher.status.StatusOverlay
import com.mindhunter.g_launcher.theme.PackKeys
import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Who draws the top row while the sticker bar is worn.
 *
 * ─── WHY NOT FLUTTER'S SystemUiMode.manual ─────────────────────────────────
 *
 * `manual` with only the bottom overlay sets the legacy FULLSCREEN flag. On
 * Android 11 and later that maps to the default bar behaviour, in which a
 * hidden bar comes back on the next TOUCH and that touch is spent revealing
 * it. On the S22 every first tap and swipe on the desktop went to the bar:
 * double tap, the drawer swipe and the pages all looked dead, and pulling
 * the shade took two swipes.
 *
 * Here the bar is hidden with "transient by swipe": touches go to the
 * desktop, and only a swipe from the top edge shows Android's bar, briefly,
 * over the desktop, without a relayout.
 *
 * `expandShade` is what a swipe on the sticker bar itself calls, so the shade
 * opens in one swipe as it does under Android's bar: through the gesture
 * accessibility service when it is on, else the status bar service, which
 * EXPAND_STATUS_BAR (a normal permission, already declared) allows.
 */
object StatusRow {

    private val main = android.os.Handler(android.os.Looper.getMainLooper())

    private const val CHANNEL = "g_launcher/status_row"

    fun setUp(messenger: BinaryMessenger, activity: () -> Activity?) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "hide" -> {
                    val a = activity()
                    if (a == null) {
                        result.success(false)
                    } else {
                        val hidden = call.argument<Boolean>("hidden") == true
                        apply(a, hidden = hidden)
                        StatusOverlay.setLauncherHidesBar(hidden)
                        result.success(true)
                    }
                }
                // The bar over other apps: the resolved pack and choices, as
                // JSON. Kept natively so it survives a reboot without Flutter.
                // 4G/5G beside the signal needs READ_PHONE_STATE, asked only
                // when the person turns that indicator on.
                "phoneState" -> result.success(
                    activity()?.let {
                        android.content.pm.PackageManager.PERMISSION_GRANTED ==
                            it.checkSelfPermission(android.Manifest.permission.READ_PHONE_STATE)
                    } == true,
                )
                "requestPhoneState" -> {
                    val a = activity()
                    if (a == null) {
                        result.success(false)
                    } else {
                        a.requestPermissions(arrayOf(android.Manifest.permission.READ_PHONE_STATE), 41)
                        result.success(true)
                    }
                }
                "overlay" -> {
                    val a = activity()
                    val json = call.argument<String>("config")
                    if (a == null || json == null) {
                        result.success(false)
                    } else {
                        StatusOverlay.configure(a.applicationContext, json)
                        BadgeBridge.recountSoon()
                        result.success(StatusOverlay.available)
                    }
                }
                // Whether the native bar is drawing the desktop's bar, so
                // Flutter leaves its own out and both never show at once.
                "drawsHome" -> result.success(StatusOverlay.drawsHome)
                // Debug readout on the Status bar page.
                "debugState" -> result.success(
                    StatusOverlay.debugState() + " listener=${BadgeBridge.bound}" +
                        " access=${activity()?.let { BadgeBridge.isEnabled(it) }}",
                )
                // The admin's phone guides, verified; off the main thread.
                "guides" -> {
                    val a = activity()
                    if (a == null) {
                        result.success("[]")
                    } else {
                        val root = java.io.File(a.applicationContext.filesDir, "packs")
                        val refresh = call.argument<Boolean>("refresh") == true
                        Thread {
                            val json = try {
                                PhoneGuides.json(
                                    CdnClient(CdnConfig.baseUrl(root)), root, PackKeys.accepted, refresh,
                                )
                            } catch (_: Exception) {
                                "[]"
                            }
                            main.post { result.success(json) }
                        }.start()
                    }
                }
                // The permission guide: which phone this is, and the page.
                "device" -> result.success(PermissionGuide.device())
                "openGuide" -> {
                    val a = activity()
                    val kind = call.argument<String>("kind")
                    result.success(
                        a != null && kind != null &&
                            PermissionGuide.open(a, kind, call.argument<String>("hint")),
                    )
                }
                "expandShade" -> {
                    val a = activity()
                    result.success(a != null && expandShade(a))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun apply(activity: Activity, hidden: Boolean) {
        val window = activity.window ?: return
        val controller = WindowCompat.getInsetsController(window, window.decorView)
        if (hidden) {
            controller.systemBarsBehavior =
                WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            controller.hide(WindowInsetsCompat.Type.statusBars())
        } else {
            controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_DEFAULT
            controller.show(WindowInsetsCompat.Type.statusBars())
        }
    }

    /** Opens the notification shade. False when neither route is available. */
    private fun expandShade(context: Context): Boolean {
        GestureAccessibilityService.instance?.let { service ->
            if (service.perform(GestureAccessibilityService.ACTION_NOTIFICATIONS)) return true
        }
        return expandThroughStatusBarService(context)
    }

    // A hidden API, but a long-standing one that launchers rely on; failing
    // quietly is the right answer on a ROM that removed it.
    @SuppressLint("WrongConstant", "PrivateApi")
    private fun expandThroughStatusBarService(context: Context): Boolean = try {
        val service = context.getSystemService("statusbar") ?: return false
        Class.forName("android.app.StatusBarManager")
            .getMethod("expandNotificationsPanel")
            .invoke(service)
        true
    } catch (_: Exception) {
        false
    }
}
