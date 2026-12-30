#!/bin/bash
# Starts the Android emulator if it is not running, then the bridge that lets
# Claude install G Launcher on it and take screenshots. Emulator only: it stops
# rather than fall back to a phone. Close the window to end it.
cd "$(dirname "$0")/apps/g_launcher" || exit 1
SDK="$HOME/Library/Android/sdk"
export PATH="$HOME/flutter/bin:$HOME/development/flutter/bin:/opt/homebrew/bin:/usr/local/bin:$SDK/platform-tools:$PATH"
command -v flutter >/dev/null || PATH="$(zsh -ic 'print -r -- $PATH' 2>/dev/null | tail -1):$PATH"
B=tool/.emu-bridge; mkdir -p "$B"
{ date; adb devices; "$SDK/emulator/emulator" -list-avds; } > "$B/start.txt" 2>&1
serial() { adb devices | awk '/^emulator-.*device$/{print $1; exit}'; }
if [ -z "$(serial)" ]; then
  AVD="$("$SDK/emulator/emulator" -list-avds | grep -v '^INFO' | head -1)"
  [ -n "$AVD" ] || { echo "FAILED no emulator is set up" >> "$B/start.txt"; exit 1; }
  nohup "$SDK/emulator/emulator" -avd "$AVD" -no-snapshot-save >/dev/null 2>&1 &
  for _ in $(seq 1 90); do [ -n "$(serial)" ] && break; sleep 2; done
fi
export ANDROID_SERIAL="$(serial)"
[ -n "$ANDROID_SERIAL" ] || { echo "FAILED the emulator did not start" >> "$B/start.txt"; exit 1; }
until [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 2; done
{ echo "READY $ANDROID_SERIAL"; adb shell wm size; adb shell wm density; adb shell settings get system font_scale; } >> "$B/start.txt"
exec bash tool/emu_bridge.sh
