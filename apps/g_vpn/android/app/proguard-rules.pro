# GoBackend reaches into these classes from native code through JNI. R8 cannot
# see those references and would strip or rename them, which fails only in
# release builds, at connect time.
-keep class com.wireguard.android.backend.** { *; }
-keep class com.wireguard.crypto.** { *; }
-keep class com.wireguard.config.** { *; }

# Room creates each generated *_Impl database through its no-arg constructor by
# reflection. Room 2.6.1's consumer rule keeps the class but not its members,
# so R8 full mode strips WorkDatabase_Impl.<init>() and WorkManager crashes
# at process start (InitializationProvider). Release builds only.
-keep class * extends androidx.room.RoomDatabase { <init>(); }

# Onion mode. hev-socks5-tunnel registers its natives on TProxy by name in
# JNI_OnLoad; a renamed or stripped class fails only in release, at connect.
-keep class com.mindberzerk.gvpn.tor.TProxy { *; }
# tor-android ships consumer rules for its JNI classes; kept here as well so
# a library update without them cannot break release builds silently.
-keep class org.torproject.jni.** { *; }
-keep class net.freehaven.tor.control.** { *; }
# IPtProxy is a gomobile binding: Go calls back into these by name.
-keep class IPtProxy.** { *; }
-keep class go.** { *; }

# Stealth. AmneziaWG's Go library calls back into its Java classes by name.
-keep class org.amnezia.awg.** { *; }
# Its proxy backend (unused, its hev module left out) refers to classes that
# are not packaged.
-dontwarn org.amnezia.awg.hevtunnel.**
