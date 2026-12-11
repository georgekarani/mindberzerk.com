package com.mindberzerk.gvpn

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Where this install's APK is, for "Send the app". A Play install is split
 * into several APKs (base plus device-specific parts) that cannot be sent as
 * one installable file, so Dart only offers sending the file when [apk]
 * reports no splits.
 */
object AppShare {
    fun setUp(messenger: BinaryMessenger, ctx: Context) {
        val app = ctx.applicationContext
        MethodChannel(messenger, "com.mindberzerk.gvpn/app").setMethodCallHandler { call, result ->
            when (call.method) {
                "apk" -> {
                    val info = app.applicationInfo
                    val splits = info.splitSourceDirs?.size ?: 0
                    result.success(
                        mapOf(
                            "path" to info.sourceDir,
                            "splits" to splits,
                            "bytes" to File(info.sourceDir).length(),
                        ),
                    )
                }
                else -> result.notImplemented()
            }
        }
    }
}
