#!/usr/bin/env bash
# One-time setup of the trials Worker on Cloudflare's free plan.
#
#   bash backend/glauncher-trials/setup.sh
#
# Creates the D1 database, applies the schema, deploys, and stores the admin
# token the panel already uses (GVPN_ADMIN_TOKEN in admin/.env.local).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$HERE"

# `npx --yes` so a first run never stops at npm's hidden "Ok to install?"
# prompt, and CI=1 with stdin closed so Wrangler never stops at its own
# "add this binding for you?" question while its output is being captured.
WRANGLER=(npx --yes wrangler@4)
export CI=1

UUID_RE='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

if grep -q 'REPLACE_WITH_ID' wrangler.toml; then
  echo "== Checking Wrangler (first run downloads it, about a minute)"
  "${WRANGLER[@]}" whoami </dev/null || { echo "Not logged in. Run: npx wrangler login"; exit 1; }
  echo "== Creating the D1 database"
  # Shown live (tee), never swallowed: a silent wait is indistinguishable
  # from a hang. The copy in $LOG is only for reading the id back.
  LOG=$(mktemp)
  "${WRANGLER[@]}" d1 create glauncher-trials </dev/null 2>&1 | tee "$LOG" || true
  ID=$(grep -oE "$UUID_RE" "$LOG" | head -1)
  if [[ -z "$ID" ]]; then
    echo "== Already exists? Looking it up"
    "${WRANGLER[@]}" d1 info glauncher-trials --json </dev/null 2>&1 | tee "$LOG" || true
    ID=$(grep -oE "$UUID_RE" "$LOG" | head -1)
  fi
  rm -f "$LOG"
  [[ -n "$ID" ]] || { echo "Could not read the database id. Run: npx wrangler login"; exit 1; }
  sed -i.bak "s/REPLACE_WITH_ID/$ID/" wrangler.toml && rm -f wrangler.toml.bak
  echo "   database $ID"
fi

echo "== Schema"
"${WRANGLER[@]}" d1 execute glauncher-trials --remote --yes --file schema.sql </dev/null

echo "== Deploy"
"${WRANGLER[@]}" deploy </dev/null

echo "== Admin token (the same one the panel uses)"
TOKEN=$(grep '^GVPN_ADMIN_TOKEN=' "$ROOT/admin/.env.local" | cut -d= -f2-)
[[ -n "$TOKEN" ]] || { echo "GVPN_ADMIN_TOKEN missing from admin/.env.local"; exit 1; }
printf '%s' "$TOKEN" | "${WRANGLER[@]}" secret put ADMIN_TOKEN

echo "== Done: https://glauncher-trials.mindberzerk.workers.dev/trial?device=$(printf '0%.0s' {1..64})"
