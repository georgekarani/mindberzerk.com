package com.mindberzerk.gvpn.stealth

import android.content.Context
import com.mindberzerk.gvpn.TunnelEngine
import org.amnezia.awg.backend.GoBackend
import org.amnezia.awg.backend.NoopTunnelActionHandler
import org.amnezia.awg.backend.Tunnel
import org.amnezia.awg.config.Config
import java.io.BufferedReader
import java.io.StringReader

/**
 * Every WireGuard tunnel: plain WireGuard (your own servers and G Servers)
 * and Stealth's AmneziaWG, WireGuard with junk packets before the handshake,
 * padded handshake messages and changed headers, so traffic filters that
 * spot WireGuard by its fixed sizes and headers let it through.
 *
 * A plain wg-quick file runs as standard WireGuard; Stealth's adds Jc, Jmin,
 * Jmax, S1, S2 and H1 to H4 (G Servers hand them out, see
 * backend/gvpn-server). ONE backend per process, made from the APPLICATION
 * context: GoBackend hands itself to its VpnService, and an Activity-scoped
 * backend would leak the Activity and lose the running tunnel.
 */
object Awg : TunnelEngine {
    @Volatile
    private var backend: GoBackend? = null

    fun backend(context: Context): GoBackend =
        backend ?: synchronized(this) {
            backend ?: GoBackend(context.applicationContext, NoopTunnelActionHandler()).also { backend = it }
        }

    /** Parses and brings up [configText]. Blocking; throws on a bad config or a refused start. */
    fun start(ctx: Context, configText: String) {
        val config = Config.parse(BufferedReader(StringReader(configText)))
        backend(ctx).setState(AwgTunnel, Tunnel.State.UP, config)
    }

    private fun up(ctx: Context) =
        runCatching { backend(ctx).getState(AwgTunnel) == Tunnel.State.UP }.getOrDefault(false)

    override fun isActive(ctx: Context) = up(ctx)

    override fun isConnected(ctx: Context) = up(ctx)

    override fun traffic(ctx: Context): Pair<Long, Long>? =
        runCatching { backend(ctx).getStatistics(AwgTunnel) }.getOrNull()?.let { it.totalRx() to it.totalTx() }

    override fun stop(ctx: Context, force: Boolean) {
        if (!up(ctx)) return
        runCatching { backend(ctx).setState(AwgTunnel, Tunnel.State.DOWN, null) }
    }
}

/** The AmneziaWG tunnel. Same session name as the WireGuard one. */
object AwgTunnel : Tunnel {
    override fun getName(): String = "gvpn"

    override fun onStateChange(newState: Tunnel.State) {
        // Read by polling, like the WireGuard tunnel.
    }

    override fun isIpv4ResolutionPreferred(): Boolean = true

    override fun isMetered(): Boolean = false
}
