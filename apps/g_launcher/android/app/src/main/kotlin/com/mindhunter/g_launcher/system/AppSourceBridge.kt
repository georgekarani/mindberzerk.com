package com.mindhunter.g_launcher.system

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Where an app came from, and the two things the app menu does with that.
 *
 * The menu offers "Play Store" and "Share" only for apps Play installed, so a
 * system app or a sideloaded APK never gets a row that opens a listing that
 * does not exist.
 *
 * A MethodChannel rather than Pigeon for the reason `ExitInfoBridge` gives:
 * adding to the launcher schema renumbers codec ids that shipped APKs agree on.
 */
object AppSourceBridge {

    private const val CHANNEL = "g_launcher/app_source"
    private const val PLAY = "com.android.vending"

    fun setUp(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            val pkg = call.argument<String>("package")
            if (pkg.isNullOrBlank()) {
                result.success(false)
                return@setMethodCallHandler
            }
            when (call.method) {
                "fromPlay" -> result.success(installer(app, pkg) == PLAY)
                "openListing" -> result.success(openListing(app, pkg))
                "share" -> result.success(share(app, pkg, call.argument<String>("label") ?: pkg))
                else -> result.notImplemented()
            }
        }
    }

    /** The package that installed [pkg], or null when unknown or not visible. */
    private fun installer(context: Context, pkg: String): String? = try {
        val pm = context.packageManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            pm.getInstallSourceInfo(pkg).installingPackageName
        } else {
            @Suppress("DEPRECATION")
            pm.getInstallerPackageName(pkg)
        }
    } catch (_: PackageManager.NameNotFoundException) {
        null
    } catch (_: IllegalArgumentException) {
        null
    }

    private fun listingUri(pkg: String): Uri =
        Uri.parse("https://play.google.com/store/apps/details?id=$pkg")

    /**
     * The app's own Play listing, in the Play app when it is there and in a
     * browser otherwise. The https form is used for both, because `market://`
     * throws on a device with no store at all.
     */
    private fun openListing(context: Context, pkg: String): Boolean {
        val inPlay = Intent(Intent.ACTION_VIEW, listingUri(pkg))
            .setPackage(PLAY)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            context.startActivity(inPlay)
            true
        } catch (_: ActivityNotFoundException) {
            try {
                context.startActivity(
                    Intent(Intent.ACTION_VIEW, listingUri(pkg))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                true
            } catch (_: ActivityNotFoundException) {
                false
            }
        }
    }

    /** The system share sheet, carrying the app's name and its Play link. */
    private fun share(context: Context, pkg: String, label: String): Boolean {
        val send = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_SUBJECT, label)
            .putExtra(Intent.EXTRA_TEXT, "$label\n${listingUri(pkg)}")
        val chooser = Intent.createChooser(send, null)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            context.startActivity(chooser)
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }
}
