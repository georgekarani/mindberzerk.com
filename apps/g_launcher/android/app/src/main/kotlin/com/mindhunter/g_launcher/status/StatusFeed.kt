package com.mindhunter.g_launcher.status

import android.app.AlarmManager
import android.app.NotificationManager
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.database.ContentObserver
import android.location.LocationManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.telephony.PhoneStateListener
import android.telephony.SignalStrength
import android.telephony.SubscriptionManager
import android.telephony.TelephonyCallback
import android.telephony.TelephonyManager
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

/**
 * The phone's state for the home screen bar: signal, mobile data and its
 * arrows, the generation, and the on/off indicators.
 *
 * ─── ONLY WHILE SOMEONE LOOKS ───────────────────────────────────────────────
 *
 * Everything is registered when the Flutter bar starts listening and dropped
 * when it stops (the desktop covered, the screen off), so the feed costs
 * nothing in other apps. There is no timer: each value arrives on Android's
 * own broadcast or callback, and a map is sent only when something changed.
 *
 * No permission is needed except for the generation (4G, 5G), which Android
 * gives only with READ_PHONE_STATE; it stays empty without it.
 */
object StatusFeed : EventChannel.StreamHandler {

    private const val CHANNEL = "g_launcher/status_feed"

    /** Android's hotspot broadcast; hidden in the SDK but sent on every version. */
    private const val HOTSPOT_CHANGED = "android.net.wifi.WIFI_AP_STATE_CHANGED"
    private const val HOTSPOT_ON = 13

    private val main = Handler(Looper.getMainLooper())

    private var context: Context? = null
    private var sink: EventChannel.EventSink? = null
    private var last: Map<String, Any>? = null

    // Current values, written on the main thread only.
    private var transport = "none"
    private var wifiLevel = -1
    private var vpn = false
    private var cellLevel = -1
    private var dataIn = false
    private var dataOut = false
    private var hotspot = false

    private var networkCallback: ConnectivityManager.NetworkCallback? = null
    private var phoneCallback: Any? = null
    private var phone: TelephonyManager? = null

    fun setUp(messenger: BinaryMessenger, context: Context) {
        this.context = context.applicationContext
        EventChannel(messenger, CHANNEL).setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        last = null
        register()
        emit()
    }

    override fun onCancel(arguments: Any?) {
        unregister()
        sink = null
    }

    // ── Sending ────────────────────────────────────────────────────────────

    /** Reads the on/off values and sends the whole state if anything moved. */
    private fun emit() {
        val c = context ?: return
        val state = mapOf(
            "transport" to transport,
            "wifiLevel" to wifiLevel,
            "cellLevel" to cellLevel,
            "mobileData" to (transport == "cellular" || mobileDataOn(c)),
            "dataIn" to dataIn,
            "dataOut" to dataOut,
            "networkType" to networkType(),
            "vpn" to vpn,
            "bluetooth" to bluetoothOn(c),
            "dnd" to dndOn(c),
            "alarm" to (c.getSystemService(AlarmManager::class.java)?.nextAlarmClock != null),
            "airplane" to (Settings.Global.getInt(c.contentResolver, Settings.Global.AIRPLANE_MODE_ON, 0) == 1),
            "hotspot" to hotspot,
            "location" to (
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
                    c.getSystemService(LocationManager::class.java)?.isLocationEnabled == true
                ),
        )
        if (state == last) return
        last = state
        sink?.success(state)
    }

    // ── Registration ───────────────────────────────────────────────────────

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == HOTSPOT_CHANGED) {
                hotspot = intent.getIntExtra("wifi_state", 0) == HOTSPOT_ON
            }
            emit()
        }
    }

    private val settingsObserver = object : ContentObserver(main) {
        override fun onChange(selfChange: Boolean) = emit()
    }

    private fun register() {
        val c = context ?: return
        val filter = IntentFilter().apply {
            addAction(BluetoothAdapter.ACTION_STATE_CHANGED)
            addAction(NotificationManager.ACTION_INTERRUPTION_FILTER_CHANGED)
            addAction(AlarmManager.ACTION_NEXT_ALARM_CLOCK_CHANGED)
            addAction(Intent.ACTION_AIRPLANE_MODE_CHANGED)
            addAction(LocationManager.MODE_CHANGED_ACTION)
            addAction(HOTSPOT_CHANGED)
        }
        ContextCompat.registerReceiver(c, receiver, filter, ContextCompat.RECEIVER_NOT_EXPORTED)
        // The hotspot broadcast is sticky: a null receiver returns its last value.
        ContextCompat.registerReceiver(
            c, null, IntentFilter(HOTSPOT_CHANGED), ContextCompat.RECEIVER_NOT_EXPORTED,
        )?.let { hotspot = it.getIntExtra("wifi_state", 0) == HOTSPOT_ON }

        val sub = SubscriptionManager.getDefaultDataSubscriptionId()
        for (key in listOf("mobile_data", "mobile_data$sub")) {
            c.contentResolver.registerContentObserver(Settings.Global.getUriFor(key), false, settingsObserver)
        }

        registerNetwork(c)
        registerPhone(c)
    }

    private fun registerNetwork(c: Context) {
        val cm = c.getSystemService(ConnectivityManager::class.java) ?: return
        val cb = object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) {
                val t = when {
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
                    else -> "none"
                }
                // RSSI rides on the capabilities (API 29+); no permission.
                val level = if (t == "wifi" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    @Suppress("DEPRECATION")
                    android.net.wifi.WifiManager.calculateSignalLevel(caps.signalStrength, 5)
                } else {
                    -1
                }
                val v = caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)
                main.post {
                    // A VPN's own network carries no radio: keep the last one seen.
                    if (t != "none" || !v) transport = t
                    if (t == "wifi") wifiLevel = level
                    vpn = v
                    emit()
                }
            }

            override fun onLost(network: Network) {
                main.post {
                    transport = "none"
                    wifiLevel = -1
                    vpn = false
                    emit()
                }
            }
        }
        try {
            cm.registerDefaultNetworkCallback(cb)
            networkCallback = cb
        } catch (_: Exception) {
            // Too many callbacks app-wide: the transport stays as last read.
        }
    }

    /** Signal level and data activity, from the SIM that carries data. */
    private fun registerPhone(c: Context) {
        val base = c.getSystemService(TelephonyManager::class.java) ?: return
        val tm = dataPhone(base)
        phone = tm
        cellLevel = readCellLevel(base, tm)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val cb = object : TelephonyCallback(),
                    TelephonyCallback.SignalStrengthsListener,
                    TelephonyCallback.DataActivityListener {
                    override fun onSignalStrengthsChanged(s: SignalStrength) = onSignal(base, s.level)
                    override fun onDataActivity(direction: Int) = onActivity(direction)
                }
                tm.registerTelephonyCallback(c.mainExecutor, cb)
                phoneCallback = cb
            } else {
                @Suppress("DEPRECATION")
                val l = object : PhoneStateListener() {
                    @Deprecated("Deprecated in Java")
                    override fun onSignalStrengthsChanged(s: SignalStrength) = onSignal(base, s.level)

                    @Deprecated("Deprecated in Java")
                    override fun onDataActivity(direction: Int) = onActivity(direction)
                }
                @Suppress("DEPRECATION")
                tm.listen(l, PhoneStateListener.LISTEN_SIGNAL_STRENGTHS or PhoneStateListener.LISTEN_DATA_ACTIVITY)
                phoneCallback = l
            }
        } catch (_: Exception) {
            // A phone that will not tell us: the level stays as first read.
            phoneCallback = null
        }
    }

    private fun onSignal(base: TelephonyManager, level: Int) {
        main.post {
            cellLevel = if (simReady(base)) level else -1
            emit()
        }
    }

    private fun onActivity(direction: Int) {
        main.post {
            dataIn = direction == TelephonyManager.DATA_ACTIVITY_IN ||
                direction == TelephonyManager.DATA_ACTIVITY_INOUT
            dataOut = direction == TelephonyManager.DATA_ACTIVITY_OUT ||
                direction == TelephonyManager.DATA_ACTIVITY_INOUT
            emit()
        }
    }

    private fun unregister() {
        val c = context ?: return
        try {
            c.unregisterReceiver(receiver)
        } catch (_: Exception) {
        }
        try {
            c.contentResolver.unregisterContentObserver(settingsObserver)
        } catch (_: Exception) {
        }
        networkCallback?.let {
            try {
                c.getSystemService(ConnectivityManager::class.java)?.unregisterNetworkCallback(it)
            } catch (_: Exception) {
            }
        }
        networkCallback = null
        val tm = phone
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                (phoneCallback as? TelephonyCallback)?.let { tm?.unregisterTelephonyCallback(it) }
            } else {
                @Suppress("DEPRECATION")
                (phoneCallback as? PhoneStateListener)?.let { tm?.listen(it, PhoneStateListener.LISTEN_NONE) }
            }
        } catch (_: Exception) {
        }
        phoneCallback = null
        phone = null
        dataIn = false
        dataOut = false
    }

    // ── Readers ────────────────────────────────────────────────────────────

    private fun readCellLevel(base: TelephonyManager, tm: TelephonyManager): Int = try {
        when {
            !simReady(base) -> -1
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.P ->
                tm.signalStrength?.level ?: base.signalStrength?.level ?: 0
            else -> 4
        }
    } catch (_: Exception) {
        -1
    }

    /**
     * Dual SIM phones may leave the default subscription unset (calls set to
     * "ask every time"), and the plain TelephonyManager then reports no SIM.
     * Any ready slot counts.
     */
    private fun simReady(tm: TelephonyManager): Boolean {
        if (tm.simState == TelephonyManager.SIM_STATE_READY) return true
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        @Suppress("DEPRECATION")
        val slots = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) tm.activeModemCount else tm.phoneCount
        return (0 until slots).any { tm.getSimState(it) == TelephonyManager.SIM_STATE_READY }
    }

    /** The switch for the data SIM: the phone's answer, else the settings keys. */
    private fun mobileDataOn(c: Context): Boolean {
        phone?.let {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                try {
                    return it.isDataEnabled
                } catch (_: Exception) {
                    // No permission on this phone: fall through to the settings.
                }
            }
        }
        val sub = SubscriptionManager.getDefaultDataSubscriptionId()
        return Settings.Global.getInt(c.contentResolver, "mobile_data$sub", -1) == 1 ||
            Settings.Global.getInt(c.contentResolver, "mobile_data", 0) == 1
    }

    /** 4G, 5G and so on, only with READ_PHONE_STATE granted; else empty. */
    @Suppress("DEPRECATION")
    private fun networkType(): String {
        val c = context ?: return ""
        val tm = phone ?: return ""
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N ||
            ContextCompat.checkSelfPermission(c, android.Manifest.permission.READ_PHONE_STATE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return ""
        }
        return try {
            when (tm.dataNetworkType) {
                TelephonyManager.NETWORK_TYPE_NR -> "5G"
                TelephonyManager.NETWORK_TYPE_LTE -> "4G"
                TelephonyManager.NETWORK_TYPE_HSPAP,
                TelephonyManager.NETWORK_TYPE_HSPA,
                TelephonyManager.NETWORK_TYPE_HSDPA,
                TelephonyManager.NETWORK_TYPE_HSUPA -> "H+"
                TelephonyManager.NETWORK_TYPE_UMTS -> "3G"
                TelephonyManager.NETWORK_TYPE_EDGE -> "E"
                TelephonyManager.NETWORK_TYPE_GPRS -> "G"
                else -> ""
            }
        } catch (_: SecurityException) {
            ""
        }
    }

    private fun bluetoothOn(c: Context): Boolean = try {
        c.getSystemService(BluetoothManager::class.java)?.adapter?.isEnabled == true
    } catch (_: SecurityException) {
        false
    }

    private fun dndOn(c: Context): Boolean {
        val f = c.getSystemService(NotificationManager::class.java)?.currentInterruptionFilter
        return f != null && f != NotificationManager.INTERRUPTION_FILTER_ALL &&
            f != NotificationManager.INTERRUPTION_FILTER_UNKNOWN
    }
}
