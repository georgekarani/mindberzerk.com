#!/usr/bin/env bash
# A/B drawer benchmark: old profile APK vs new build, same phone, same steps.
# Usage: ./scripts/drawer_ab.sh   (run from apps/g_launcher, phone on USB)
set -euo pipefail
export ANDROID_SERIAL="${ANDROID_SERIAL:-RFCT301FRFE}"
OUT="$(pwd)/perf_ab"; mkdir -p "$OUT"
APK=build/app/outputs/flutter-apk/app-profile.apk

measure () {  # $1 = label
  adb install -r "$OUT/$1.apk" >/dev/null
  adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null
  echo ">> [$1] Warm-up: open and close the drawer once, then wait. Press Enter."; read -r
  echo ">> [$1] Recording 15 s: open and close the drawer 5 times NOW."
  adb shell simpleperf record --app com.mindhunter.g_launcher -g --duration 15 -o /data/local/tmp/ab.data 2>/dev/null
  adb shell simpleperf report -i /data/local/tmp/ab.data --sort comm -n > "$OUT/$1_threads.txt" 2>/dev/null
  adb shell simpleperf report -i /data/local/tmp/ab.data --sort comm,symbol -n --percent-limit 0.5 > "$OUT/$1_symbols.txt" 2>/dev/null
  echo ">> [$1] done"; head -20 "$OUT/$1_threads.txt"
}

# Skip the baseline when it has already been recorded.
if [[ ! -f "$OUT/old_threads.txt" ]]; then
  cp "$APK" "$OUT/old.apk"
  measure old
fi
flutter analyze lib/features/drawer/app_icon.dart
flutter build apk --profile
cp "$APK" "$OUT/new.apk"
measure new
echo "Results in $OUT"
