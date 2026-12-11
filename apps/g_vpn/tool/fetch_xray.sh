#!/usr/bin/env bash
# Puts Xray-core (MPL-2.0, XTLS) into jniLibs as libxray.so, one per ABI,
# for Stealth's VLESS + Reality. Android extracts native libraries on install
# (see packaging.jniLibs.useLegacyPackaging), so it runs as an executable the
# way OpenVPN's libovpnexec.so does. Xray ships Android builds for arm64 and
# x86_64 only; 32-bit phones use AmneziaWG instead.
#
#   bash tool/fetch_xray.sh            # the pinned version
#   bash tool/fetch_xray.sh v26.11.9
set -euo pipefail
VERSION="${1:-v26.11.9}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
LIBS="$HERE/android/app/src/main/jniLibs"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

for pair in "arm64-v8a:arm64-v8a" "amd64:x86_64"; do
  SRC="${pair%%:*}"; ABI="${pair##*:}"
  ZIP="Xray-android-$SRC.zip"
  URL="https://github.com/XTLS/Xray-core/releases/download/$VERSION/$ZIP"
  curl -fsSL -o "$TMP/$ZIP" "$URL"
  curl -fsSL -o "$TMP/$ZIP.dgst" "$URL.dgst"
  WANT=$(grep -i 'SHA2-256' "$TMP/$ZIP.dgst" | awk -F'= ' '{print $2}' | tr -d '[:space:]')
  GOT=$(sha256sum "$TMP/$ZIP" | awk '{print $1}')
  [[ "$WANT" == "$GOT" ]] || { echo "Checksum mismatch for $ZIP"; exit 1; }
  rm -rf "$TMP/x" && mkdir "$TMP/x" && unzip -q "$TMP/$ZIP" xray -d "$TMP/x"
  install -d "$LIBS/$ABI"
  install -m 755 "$TMP/x/xray" "$LIBS/$ABI/libxray.so"
  echo "$ABI: $(du -h "$LIBS/$ABI/libxray.so" | cut -f1)"
done
echo "$VERSION" > "$LIBS/XRAY_VERSION"
