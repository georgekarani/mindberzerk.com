# Native code for Onion mode. Only hev-socks5-tunnel (MIT), vendored from
# upstream with its third-part submodules; see hev-socks5-tunnel/VENDORED.txt.
# Its JNI class name is set in hevtunnel/build.gradle.kts (PKGNAME / CLSNAME).
include $(call my-dir)/hev-socks5-tunnel/Android.mk
