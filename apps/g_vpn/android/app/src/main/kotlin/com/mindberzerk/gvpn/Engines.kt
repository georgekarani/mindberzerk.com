package com.mindberzerk.gvpn

import android.content.Context
import com.mindberzerk.gvpn.tor.TorEngine
import com.wireguard.android.backend.Tunnel
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * One way of carrying the phone's traffic. G VPN runs exactly one at a time.
 *
 * Every reader of "is the VPN on" (the Pigeon status, the notification, the
 * Quick Settings tile, the family provider for G Launcher and G Recovery)
 * goes through [Engines], so a new engine is one adapter here instead of a
 * new branch in each of those places.
 */
interface TunnelEngine {
    /** Running in any state: connecting, connected or retrying. */
    fun isActive(ctx: Context): Boolean

    /** Traffic is flowing through the tunnel. */
    fun isConnected(ctx: Context): Boolean

    /** Running, not passing traffic, and not a first connect in flight. */
    fun isReconnecting(ctx: Context): Boolean = false

    /** Bytes received and sent this session, or null when the engine cannot say. */
    fun traffic(ctx: Context): Pair<Long, Long>? = null

    /**
     * Stops the engine and waits until it is down or a timeout passes.
     * Blocking: call it from a worker thread, never the main thread.
     * [force] skips any graceful goodbye to the server (used for pauses).
     */
    fun stop(ctx: Context, force: Boolean = false)
}

object Engines {
    /** The official WireGuard backend: the user's own servers and G Servers. */
    val wireGuard: TunnelEngine = object : TunnelEngine {
        private fun up(ctx: Context) =
            runCatching { WireGuard.backend(ctx).getState(GTunnel) == Tunnel.State.UP }.getOrDefault(false)

        override fun isActive(ctx: Context) = up(ctx)

        override fun isConnected(ctx: Context) = up(ctx)

        override fun traffic(ctx: Context): Pair<Long, Long>? =
            runCatching { WireGuard.backend(ctx).getStatistics(GTunnel) }.getOrNull()?.let { it.totalRx() to it.totalTx() }

        override fun stop(ctx: Context, force: Boolean) {
            runCatching { WireGuard.backend(ctx).setState(GTunnel, Tunnel.State.DOWN, null) }
        }
    }

    /** OpenVPN for Android: VPN Gate servers without SSTP. */
    val openVpn: TunnelEngine = object : TunnelEngine {
        override fun isActive(ctx: Context) = OpenVpnEngine.isActive

        override fun isConnected(ctx: Context) = OpenVpnEngine.isConnected

        override fun isReconnecting(ctx: Context) = OpenVpnEngine.isReconnecting

        override fun traffic(ctx: Context) = OpenVpnEngine.rxBytes to OpenVpnEngine.txBytes

        override fun stop(ctx: Context, force: Boolean) {
            if (!OpenVpnEngine.isActive) return
            val latch = CountDownLatch(1)
            if (force) {
                OpenVpnEngine.forceStop(ctx) { latch.countDown() }
            } else {
                OpenVpnEngine.disconnect(ctx) { latch.countDown() }
            }
            latch.await(10, TimeUnit.SECONDS)
        }
    }

    /** Open SSTP Client: VPN Gate servers over SSTP. */
    val sstp = SstpTunnel

    /** Onion mode: the phone's traffic through Tor. */
    val tor: TunnelEngine = TorEngine

    /** Stealth on G Servers: AmneziaWG. */
    val amnezia: TunnelEngine = com.mindberzerk.gvpn.stealth.Awg

    /** Stealth on G Servers: VLESS + Reality through Xray. */
    val reality: TunnelEngine = com.mindberzerk.gvpn.stealth.RealityEngine

    /** Status order: the first engine that reports a state wins. */
    val all: List<TunnelEngine> = listOf(openVpn, sstp, tor, reality, amnezia, wireGuard)

    fun anyActive(ctx: Context) = all.any { it.isActive(ctx) }

    fun anyConnected(ctx: Context) = all.any { it.isConnected(ctx) }

    fun anyReconnecting(ctx: Context) = all.any { it.isReconnecting(ctx) }

    /** Blocking. Stops every engine except [keep]; one failing never blocks the rest. */
    fun stopAll(ctx: Context, keep: TunnelEngine? = null, force: Boolean = false) {
        for (engine in all) {
            if (engine !== keep) runCatching { engine.stop(ctx, force) }
        }
    }
}

/**
 * Open SSTP Client: VPN Gate servers over SSTP. A named object (not an
 * anonymous one) so VpnHost can reach [connecting].
 */
object SstpTunnel : TunnelEngine {
    /**
     * True while a connect of ours waits for the tunnel. During that
     * window "active but not connected" is a first connect, not a retry.
     */
    @Volatile
    var connecting = false

    override fun isActive(ctx: Context) = SstpEngine.isActive(ctx)

    override fun isConnected(ctx: Context) = SstpEngine.isConnected(ctx)

    override fun isReconnecting(ctx: Context) = isActive(ctx) && !isConnected(ctx) && !connecting

    override fun stop(ctx: Context, force: Boolean) {
        if (!SstpEngine.isActive(ctx)) return
        SstpEngine.disconnect(ctx)
        val deadline = System.currentTimeMillis() + 5_000
        while (SstpEngine.isActive(ctx) && System.currentTimeMillis() < deadline) Thread.sleep(100)
    }
}
