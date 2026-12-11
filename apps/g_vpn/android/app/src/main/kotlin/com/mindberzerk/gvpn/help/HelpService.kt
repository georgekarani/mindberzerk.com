package com.mindberzerk.gvpn.help

import IPtProxy.SnowflakeClientEvents
import IPtProxy.SnowflakeProxy
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.BatteryManager
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import com.mindberzerk.gvpn.MainActivity
import com.mindberzerk.gvpn.R
import java.time.LocalDate
import java.util.concurrent.Executors

/**
 * "Help someone connect": while on, the phone runs a Snowflake proxy
 * (IPtProxy, MIT), the volunteer side of Tor's Snowflake bridge. People in
 * countries that block Tor reach the Tor network through it.
 *
 * Runs only while the user's rules allow (Wi-Fi only, charging only, a
 * monthly data limit) and pauses by itself otherwise. Nothing about the
 * people helped is kept: only counts, and bytes for the data limit.
 */
class HelpService : Service() {

    private var proxy: SnowflakeProxy? = null
    private val worker = Executors.newSingleThreadExecutor()
    private var networkCallback: ConnectivityManager.NetworkCallback? = null

    private val powerReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = evaluate()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        ensureChannel(this)
        ServiceCompat.startForeground(
            this,
            NOTIFICATION_ID,
            notification(HelpState.load(this).pausedReason),
            if (Build.VERSION.SDK_INT >= 34) ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE else 0,
        )
        ContextCompat.registerReceiver(
            this,
            powerReceiver,
            IntentFilter().apply {
                addAction(Intent.ACTION_POWER_CONNECTED)
                addAction(Intent.ACTION_POWER_DISCONNECTED)
            },
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        val cm = getSystemService(ConnectivityManager::class.java)
        networkCallback = object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) = evaluate()
            override fun onLost(network: Network) = evaluate()
        }.also { cm.registerDefaultNetworkCallback(it) }
        running = true
        evaluate()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            HelpState.setOn(this, false)
            stopSelf()
            return START_NOT_STICKY
        }
        evaluate()
        return START_STICKY
    }

    override fun onDestroy() {
        running = false
        runCatching { unregisterReceiver(powerReceiver) }
        networkCallback?.let { runCatching { getSystemService(ConnectivityManager::class.java).unregisterNetworkCallback(it) } }
        worker.execute { stopProxy() }
        worker.shutdown()
        HelpState.setActive(this, false, null)
        super.onDestroy()
    }

    /** Starts or pauses the proxy to match the rules, and says why in the notification. */
    private fun evaluate() {
        worker.execute {
            val reason = pauseReason()
            if (reason == null) startProxy() else stopProxy()
            HelpState.setActive(this, reason == null, reason)
            getSystemService(NotificationManager::class.java).notify(NOTIFICATION_ID, notification(reason))
        }
    }

    /** Null when helping is allowed now, else "wifi", "charging" or "limit". */
    private fun pauseReason(): String? {
        val rules = HelpState.load(this)
        if (rules.wifiOnly && !onUnmeteredWifi()) return "wifi"
        if (rules.chargingOnly && !charging()) return "charging"
        if (rules.limitMb > 0 && rules.monthBytes >= rules.limitMb * 1_000_000L) return "limit"
        return null
    }

    private fun onUnmeteredWifi(): Boolean {
        val cm = getSystemService(ConnectivityManager::class.java)
        val caps = cm.getNetworkCapabilities(cm.activeNetwork) ?: return false
        return caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
    }

    private fun charging(): Boolean {
        val bm = getSystemService(BatteryManager::class.java)
        return bm?.isCharging == true
    }

    private fun startProxy() {
        if (proxy?.isRunning == true) return
        val p = SnowflakeProxy().apply {
            // One person at a time keeps the phone's share small.
            capacity = 1
            pollInterval = 120
            summaryInterval = 60
            clientEvents = Events(applicationContext)
        }
        try {
            p.start()
            proxy = p
        } catch (e: Exception) {
            HelpState.setActive(this, false, "error")
        }
    }

    private fun stopProxy() {
        proxy?.let { runCatching { it.stop() } }
        proxy = null
    }

    private fun notification(reason: String?) = NotificationCompat.Builder(this, CHANNEL)
        .setSmallIcon(R.drawable.ic_stat_gvpn)
        .setContentTitle(getString(R.string.gvpn_help_title))
        .setContentText(getString(if (reason == null) R.string.gvpn_help_on else R.string.gvpn_help_paused))
        .setOngoing(true)
        .setSilent(true)
        .setContentIntent(
            PendingIntent.getActivity(
                this, 0, Intent(this, MainActivity::class.java),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ),
        )
        .addAction(
            0,
            getString(R.string.gvpn_help_stop),
            PendingIntent.getService(
                this, 1, Intent(this, HelpService::class.java).setAction(ACTION_STOP),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ),
        )
        .build()

    /** Counts people helped and bytes shared. Called on IPtProxy's own thread. */
    private class Events(private val app: Context) : SnowflakeClientEvents {
        override fun connected() = HelpState.addHelped(app)
        override fun connectionFailed() = Unit
        override fun disconnected(country: String?) = Unit
        override fun natTypeUpdated(natType: String?) = Unit

        override fun stats(
            connectionCount: Long,
            failedConnectionCount: Long,
            inboundBytes: Long,
            outboundBytes: Long,
            inboundUnit: String?,
            outboundUnit: String?,
            summaryInterval: Long,
        ) {
            HelpState.addBytes(app, toBytes(inboundBytes, inboundUnit) + toBytes(outboundBytes, outboundUnit))
        }

        private fun toBytes(value: Long, unit: String?): Long = value * when (unit?.uppercase()) {
            "KB" -> 1_000L
            "MB" -> 1_000_000L
            "GB" -> 1_000_000_000L
            else -> 1L
        }
    }

    companion object {
        private const val CHANNEL = "gvpn_help"
        private const val NOTIFICATION_ID = 4711
        private const val ACTION_STOP = "com.mindberzerk.gvpn.help.STOP"

        @Volatile
        var running = false
            private set

        fun start(ctx: Context) {
            HelpState.setOn(ctx, true)
            ContextCompat.startForegroundService(ctx, Intent(ctx, HelpService::class.java))
        }

        fun stop(ctx: Context) {
            HelpState.setOn(ctx, false)
            ctx.stopService(Intent(ctx, HelpService::class.java))
        }

        private fun ensureChannel(ctx: Context) {
            val nm = ctx.getSystemService(NotificationManager::class.java)
            if (nm.getNotificationChannel(CHANNEL) != null) return
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, ctx.getString(R.string.gvpn_help_title), NotificationManager.IMPORTANCE_MIN),
            )
        }
    }
}

/** Rules and counts, in private preferences. Counts roll over by day and month. */
internal object HelpState {
    private const val PREFS = "gvpn_help"

    data class Snapshot(
        val on: Boolean,
        val active: Boolean,
        val pausedReason: String?,
        val wifiOnly: Boolean,
        val chargingOnly: Boolean,
        val limitMb: Long,
        val today: Long,
        val month: Long,
        val monthBytes: Long,
    )

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun load(ctx: Context): Snapshot {
        roll(ctx)
        val p = prefs(ctx)
        return Snapshot(
            on = p.getBoolean("on", false),
            active = p.getBoolean("active", false) && HelpService.running,
            pausedReason = p.getString("paused", null),
            wifiOnly = p.getBoolean("wifiOnly", true),
            chargingOnly = p.getBoolean("chargingOnly", true),
            limitMb = p.getLong("limitMb", 1000),
            today = p.getLong("today", 0),
            month = p.getLong("month", 0),
            monthBytes = p.getLong("monthBytes", 0),
        )
    }

    fun setOn(ctx: Context, on: Boolean) = prefs(ctx).edit().putBoolean("on", on).apply()

    fun setActive(ctx: Context, active: Boolean, reason: String?) =
        prefs(ctx).edit().putBoolean("active", active).putString("paused", reason).apply()

    fun setRules(ctx: Context, wifiOnly: Boolean, chargingOnly: Boolean, limitMb: Long) =
        prefs(ctx).edit().putBoolean("wifiOnly", wifiOnly).putBoolean("chargingOnly", chargingOnly)
            .putLong("limitMb", limitMb).apply()

    @Synchronized
    fun addHelped(ctx: Context) {
        roll(ctx)
        val p = prefs(ctx)
        p.edit().putLong("today", p.getLong("today", 0) + 1).putLong("month", p.getLong("month", 0) + 1).apply()
    }

    @Synchronized
    fun addBytes(ctx: Context, bytes: Long) {
        if (bytes <= 0) return
        roll(ctx)
        val p = prefs(ctx)
        p.edit().putLong("monthBytes", p.getLong("monthBytes", 0) + bytes).apply()
    }

    /** Resets the day's count on a new day and the month's on a new month. */
    @Synchronized
    private fun roll(ctx: Context) {
        val p = prefs(ctx)
        val now = LocalDate.now()
        val day = now.toString()
        val month = day.substring(0, 7)
        val e = p.edit()
        if (p.getString("day", null) != day) e.putString("day", day).putLong("today", 0)
        if (p.getString("monthKey", null) != month) e.putString("monthKey", month).putLong("month", 0).putLong("monthBytes", 0)
        e.apply()
    }
}
