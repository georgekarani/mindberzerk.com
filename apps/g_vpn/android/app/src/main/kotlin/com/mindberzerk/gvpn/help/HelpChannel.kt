package com.mindberzerk.gvpn.help

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Dart's handle on "Help someone connect". A plain method channel rather
 * than Pigeon: four calls with flat arguments.
 */
object HelpChannel {
    fun setUp(messenger: BinaryMessenger, ctx: Context) {
        val app = ctx.applicationContext
        MethodChannel(messenger, "com.mindberzerk.gvpn/help").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(status(app))
                "start" -> {
                    HelpService.start(app)
                    result.success(status(app))
                }
                "stop" -> {
                    HelpService.stop(app)
                    result.success(status(app))
                }
                "setRules" -> {
                    HelpState.setRules(
                        app,
                        wifiOnly = call.argument<Boolean>("wifiOnly") ?: true,
                        chargingOnly = call.argument<Boolean>("chargingOnly") ?: true,
                        limitMb = (call.argument<Number>("limitMb") ?: 1000).toLong(),
                    )
                    // A running service re-checks its rules on the next start command.
                    if (HelpService.running) HelpService.start(app)
                    result.success(status(app))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun status(ctx: Context): Map<String, Any?> {
        val s = HelpState.load(ctx)
        return mapOf(
            "on" to s.on,
            "active" to s.active,
            "paused" to s.pausedReason,
            "wifiOnly" to s.wifiOnly,
            "chargingOnly" to s.chargingOnly,
            "limitMb" to s.limitMb,
            "today" to s.today,
            "month" to s.month,
            "monthBytes" to s.monthBytes,
        )
    }
}
