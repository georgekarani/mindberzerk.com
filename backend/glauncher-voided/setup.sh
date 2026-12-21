#!/usr/bin/env bash
# One-time setup of the voided purchases Worker on Cloudflare's free plan.
#
#   bash backend/glauncher-voided/setup.sh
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
  "${WRANGLER[@]}" d1 create glauncher-voided </dev/null 2>&1 | tee "$LOG" || true
  ID=$(grep -oE "$UUID_RE" "$LOG" | head -1)
  if [[ -z "$ID" ]]; then
    echo "== Already exists? Looking it up"
    "${WRANGLER[@]}" d1 info glauncher-voided --json </dev/null 2>&1 | tee "$LOG" || true
    ID=$(grep -oE "$UUID_RE" "$LOG" | head -1)
  fi
  rm -f "$LOG"
  [[ -n "$ID" ]] || { echo "Could not read the database id. Run: npx wrangler login"; exit 1; }
  sed -i.bak "s/REPLACE_WITH_ID/$ID/" wrangler.toml && rm -f wrangler.toml.bak
  echo "   database $ID"
fi

echo "== Schema"
"${WRANGLER[@]}" d1 execute glauncher-voided --remote --yes --file schema.sql </dev/null

echo "== Deploy"
"${WRANGLER[@]}" deploy </dev/null

echo "== Admin token (the same one the panel uses)"
TOKEN=$(grep '^GVPN_ADMIN_TOKEN=' "$ROOT/admin/.env.local" | cut -d= -f2-)
[[ -n "$TOKEN" ]] || { echo "GVPN_ADMIN_TOKEN missing from admin/.env.local"; exit 1; }
printf '%s' "$TOKEN" | "${WRANGLER[@]}" secret put ADMIN_TOKEN

echo "== Play service account"
SA="${PLAY_SA_JSON:-}"
if [[ -n "$SA" && -f "$SA" ]]; then
  "${WRANGLER[@]}" secret put PLAY_SERVICE_ACCOUNT < "$SA"
else
  echo "   Skipped. Run again with PLAY_SA_JSON=/path/to/service-account.json"
fi

echo "== Done. First sync: curl -X POST -H \"authorization: Bearer \$TOKEN\" https://glauncher-voided.mindberzerk.workers.dev/admin/sync"
