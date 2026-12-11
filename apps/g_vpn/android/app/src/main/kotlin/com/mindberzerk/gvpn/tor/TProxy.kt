package com.mindberzerk.gvpn.tor

/**
 * JNI front for hev-socks5-tunnel (MIT), built from
 * android/hevtunnel/src/main/jni/hev-socks5-tunnel.
 *
 * The library registers these natives on this exact class in JNI_OnLoad;
 * the name is passed at compile time (PKGNAME / CLSNAME in hevtunnel/build.gradle.kts),
 * so renaming or moving this file breaks the link at runtime.
 */
object TProxy {
    init {
        System.loadLibrary("hev-socks5-tunnel")
    }

    /**
     * Starts the tunnel on its own native thread: packets read from [tunFd]
     * become SOCKS5 connections to Tor, as set out in the YAML at [configPath].
     */
    @JvmStatic
    external fun TProxyStartService(configPath: String, tunFd: Int): Boolean

    /** Stops the tunnel and joins its thread. Safe to call when stopped. */
    @JvmStatic
    external fun TProxyStopService(): Boolean

    @JvmStatic
    external fun TProxyIsRunning(): Boolean

    /**
     * [txPackets, txBytes, rxPackets, rxBytes], counted at the TUN device:
     * tx is read from the device (apps' upload), rx written to it (download).
     */
    @JvmStatic
    external fun TProxyGetStats(): LongArray?
}
