/**
 * hev-socks5-tunnel (MIT), the packet-to-SOCKS tunnel behind Onion mode.
 *
 * A module of its own because Flutter's Gradle plugin already sets the app
 * module's externalNativeBuild, and AGP allows one per module. This module
 * ships only libhev-socks5-tunnel.so; its JNI class lives in the app
 * (com.mindberzerk.gvpn.tor.TProxy) and is named below.
 */
plugins {
    id("com.android.library")
}

// Same NDK as the app (Flutter's), so one toolchain builds everything.
val appNdkVersion: String =
    project(":app").extensions.getByType<com.android.build.api.dsl.ApplicationExtension>().ndkVersion

android {
    namespace = "com.mindberzerk.gvpn.hevtunnel"
    compileSdk = 36
    ndkVersion = appNdkVersion

    defaultConfig {
        minSdk = 24
        externalNativeBuild {
            ndkBuild {
                // The JNI class the library registers its natives on. Must
                // match app/src/main/kotlin/com/mindberzerk/gvpn/tor/TProxy.kt.
                cFlags += listOf("-DPKGNAME=com/mindberzerk/gvpn/tor", "-DCLSNAME=TProxy", "-O3")
                arguments += listOf("APP_PLATFORM=android-24", "APP_SUPPORT_FLEXIBLE_PAGE_SIZES=true")
                // The shared library only; upstream also defines a CLI binary.
                targets += "hev-socks5-tunnel"
                // The ABIs Flutter ships. 32-bit x86 is not one of them.
                abiFilters += listOf("arm64-v8a", "armeabi-v7a", "x86_64")
            }
        }
    }

    externalNativeBuild {
        ndkBuild {
            path = file("src/main/jni/Android.mk")
        }
    }
}
