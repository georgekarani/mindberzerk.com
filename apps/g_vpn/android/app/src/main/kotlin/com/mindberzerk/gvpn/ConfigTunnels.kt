package com.mindberzerk.gvpn

import android.content.Context
import com.mindberzerk.gvpn.stealth.Awg
import com.mindberzerk.gvpn.stealth.RealityEngine
import com.wireguard.android.backend.Tunnel
import com.wireguard.config.Config
import java.io.BufferedReader
import java.io.StringReader

/**
 * The engines started from config text: WireGuard (your own servers and
 * G Servers), and Stealth's AmneziaWG and VLESS + Reality (G Servers). The
 * text alone says which: a [Reality] section, or AmneziaWG's Jc line, or a
 * plain wg-quick file. Connect, resume after a pause and auto-connect all
 * start through here, so each handles all three.
 */
object ConfigTunnels {
    enum class Kind { WIREGUARD, AMNEZIA, REALITY }

    private val awgLine = Regex("""(?im)^\s*Jc\s*=""")

    fun kindOf(configText: String): Kind = when {
        RealityEngine.isReality(configText) -> Kind.REALITY
        awgLine.containsMatchIn(configText) -> Kind.AMNEZIA
        else -> Kind.WIREGUARD
    }

    fun engineFor(kind: Kind): TunnelEngine = when (kind) {
        Kind.WIREGUARD -> Engines.wireGuard
        Kind.AMNEZIA -> Engines.amnezia
        Kind.REALITY -> Engines.reality
    }

    /**
     * Stops every other engine, then brings up [configText]. Blocking.
     * Throws the engine's own exception on a bad config or a failed start.
     */
    fun start(ctx: Context, configText: String) {
        val kind = kindOf(configText)
        Engines.stopAll(ctx, keep = engineFor(kind))
        when (kind) {
            Kind.WIREGUARD -> {
                val config = Config.parse(BufferedReader(StringReader(configText)))
                WireGuard.backend(ctx).setState(GTunnel, Tunnel.State.UP, config)
            }
            Kind.AMNEZIA -> Awg.start(ctx, configText)
            // Reality proves the way works before it reports up.
            Kind.REALITY -> return RealityEngine.start(ctx, configText)
        }
        if (configText.lineSequence().any { it.trim() == CHECK_HANDSHAKE }) awaitHandshake(ctx, kind)
    }

    /**
     * WireGuard and AmneziaWG run over UDP and come "up" whether or not the
     * server answers. G Servers' configs ask for proof: a handshake within
     * [HANDSHAKE_WAIT_MS], or the tunnel is taken down and the start fails,
     * so the app can try the next way in.
     */
    private fun awaitHandshake(ctx: Context, kind: Kind) {
        val deadline = System.currentTimeMillis() + HANDSHAKE_WAIT_MS
        while (System.currentTimeMillis() < deadline) {
            if (latestHandshake(ctx, kind) > 0) return
            Thread.sleep(250)
        }
        engineFor(kind).stop(ctx)
        throw IllegalStateException("no_handshake")
    }

    private fun latestHandshake(ctx: Context, kind: Kind): Long = runCatching {
        when (kind) {
            Kind.WIREGUARD -> {
                val stats = WireGuard.backend(ctx).getStatistics(GTunnel)
                stats.peers().maxOfOrNull { stats.peer(it)?.latestHandshakeEpochMillis() ?: 0L } ?: 0L
            }
            Kind.AMNEZIA -> {
                val stats = Awg.backend(ctx).getStatistics(com.mindberzerk.gvpn.stealth.AwgTunnel)
                stats.peers().maxOfOrNull { stats.peer(it)?.latestHandshakeEpochMillis() ?: 0L } ?: 0L
            }
            Kind.REALITY -> 1L
        }
    }.getOrDefault(0L)

    /** The comment line G Server configs carry to ask for [awaitHandshake]. */
    private const val CHECK_HANDSHAKE = "# CheckHandshake"
    private const val HANDSHAKE_WAIT_MS = 12_000L
}
