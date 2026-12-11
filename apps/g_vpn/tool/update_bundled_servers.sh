#!/usr/bin/env bash
# Refreshes the server list shipped inside the app: the list of last resort
# for networks that block both list addresses. Run before each release build.
#
#   bash tool/update_bundled_servers.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$HERE/assets/servers/community.json"
for URL in https://gvpn-servers.mindberzerk.workers.dev/community https://gvpn-servers.mindberzerk.com/community; do
  if curl -fsS --max-time 20 "$URL" -o "$OUT.tmp"; then
    python3 -c "import json,sys; d=json.load(open(sys.argv[1])); assert d['servers'], 'empty list'; print(len(d['servers']), 'servers')" "$OUT.tmp"
    mv "$OUT.tmp" "$OUT"
    exit 0
  fi
done
rm -f "$OUT.tmp"
echo "Could not download the server list." >&2
exit 1
