#!/bin/bash
# G Launcher checks: format the changed Dart files, analyze, then run the tests.
# Double-click it, or run: bash check_g_launcher.command
set -uo pipefail
cd "$(dirname "$0")/apps/g_launcher" || exit 1
export PATH="$HOME/flutter/bin:$HOME/development/flutter/bin:$HOME/fvm/default/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
[ -f "$HOME/.zshrc" ] && ! command -v flutter >/dev/null && PATH="$(zsh -ic 'print -r -- $PATH' 2>/dev/null | tail -1):$PATH"
LOG="$PWD/../../.check_g_launcher.log"
exec > >(tee "$LOG") 2>&1
echo "G Launcher checks, $(date)"
command -v flutter >/dev/null || { echo "RESULT: flutter not found"; exit 1; }
# Packages first: without them dart format cannot tell the project's Dart version
# and rewrites whole files in the newer style.
flutter pub get >/dev/null || { echo "RESULT: pub get failed"; exit 1; }
{ git diff --name-only --relative -- lib test; git ls-files --others --exclude-standard -- lib test; } |
  grep '\.dart$' | xargs dart format
echo "== analyze"; flutter analyze; A=$?
echo "== test"; flutter test; T=$?
echo "RESULT: analyze=$A test=$T"
