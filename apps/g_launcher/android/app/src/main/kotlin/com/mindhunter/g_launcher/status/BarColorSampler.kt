package com.mindhunter.g_launcher.status

import android.accessibilityservice.AccessibilityService
import android.graphics.Bitmap
import android.graphics.Color
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Display
import androidx.annotation.RequiresApi
import java.util.concurrent.Executor

/**
 * Reads the colour an app paints just under the status bar, so the bar can
 * match it and look transparent in every app.
 *
 * A see-through bar over another app would show Android's own icons through
 * ours, drawn twice, and an app's declared theme colour is wrong too often
 * (WhatsApp dark declares its brand green). The honest answer is the pixels:
 * one screenshot through the gestures service when an app comes to the
 * front, sampled at a few points of the row right below the bar, then
 * dropped. Nothing is kept or sent anywhere.
 *
 * Android 11+ only (AccessibilityService.takeScreenshot); older phones keep
 * the pack's colour. Android allows about one screenshot a second, so a
 * refused one is retried once.
 */
internal object BarColorSampler {

    private val main = Handler(Looper.getMainLooper())
    private val direct = Executor { it.run() }

    /** Samples, then calls [done] on the main thread with the colour or null. */
    fun sample(service: AccessibilityService, belowY: Int, done: (AppBarColors.BarColor?) -> Unit) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            done(null)
            return
        }
        take(service, belowY, retry = true, done)
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun take(
        service: AccessibilityService,
        belowY: Int,
        retry: Boolean,
        done: (AppBarColors.BarColor?) -> Unit,
    ) {
        try {
            service.takeScreenshot(
                Display.DEFAULT_DISPLAY,
                direct,
                object : AccessibilityService.TakeScreenshotCallback {
                    override fun onSuccess(result: AccessibilityService.ScreenshotResult) {
                        val color = read(result, belowY)
                        main.post { done(color) }
                    }

                    override fun onFailure(errorCode: Int) {
                        if (retry) {
                            main.postDelayed({ take(service, belowY, retry = false, done) }, 1100)
                        } else {
                            main.post { done(null) }
                        }
                    }
                },
            )
        } catch (_: Exception) {
            main.post { done(null) }
        }
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun read(result: AccessibilityService.ScreenshotResult, belowY: Int): AppBarColors.BarColor? {
        val buffer = result.hardwareBuffer
        try {
            val hw = Bitmap.wrapHardwareBuffer(buffer, result.colorSpace) ?: return null
            // Only the one row is needed; copying a thin strip keeps this to
            // a few kilobytes instead of the whole screen.
            val y = belowY.coerceIn(0, hw.height - 1)
            // Cropping a hardware bitmap is not supported on every GPU
            // driver; the whole-screen copy is the fallback.
            val (soft, row) = try {
                val strip = Bitmap.createBitmap(hw, 0, y, hw.width, 1)
                val copy = strip.copy(Bitmap.Config.ARGB_8888, false)
                strip.recycle()
                copy to 0
            } catch (_: Exception) {
                hw.copy(Bitmap.Config.ARGB_8888, false) to y
            }
            hw.recycle()
            if (soft == null) return null
            val w = soft.width
            val picks = intArrayOf(w / 8, w / 4, w / 2, w * 3 / 4, w * 7 / 8).map { soft.getPixel(it, row) }
            soft.recycle()
            // The most common of five, so an avatar or a button in the row
            // does not decide the colour.
            val color = picks.groupingBy { it }.eachCount().maxByOrNull { it.value }?.key ?: picks[2]
            val opaque = color or 0xFF000000.toInt()
            val luminance = (0.299 * Color.red(opaque) + 0.587 * Color.green(opaque) +
                0.114 * Color.blue(opaque)) / 255.0
            return AppBarColors.BarColor(opaque, lightBar = luminance > 0.6)
        } catch (_: Exception) {
            return null
        } finally {
            buffer.close()
        }
    }
}
