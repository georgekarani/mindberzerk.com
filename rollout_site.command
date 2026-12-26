#!/bin/bash
# mindberzerk.com: push main and start a new Firebase App Hosting rollout, the
# same as pressing "Create rollout" in the Firebase console, then check that the
# site answers. Double-click it, or run: bash rollout_site.command
#
# Only pushes commits that already exist. It never commits and never force-pushes.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
PROJECT=mindberzerk-3eaf5
BACKEND=mindberzerk
LOG="$PWD/.rollout_site.log"
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.npm-global/bin:$PATH"
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh" >/dev/null 2>&1
exec > >(tee "$LOG") 2>&1
fail() { echo "RESULT: FAILED - $1"; exit 1; }

echo "mindberzerk.com rollout, $(date)"
[ "$(git branch --show-current)" = main ] || fail "switch to the main branch first"
if [ -n "$(git status --porcelain -- admin)" ]; then
  echo "Note: admin/ has uncommitted changes. They are not part of this rollout."
fi

echo "== Pushing main"
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=15"
git push origin main || fail "git push (check this Mac's GitHub sign-in)"
COMMIT=$(git rev-parse HEAD)

if command -v firebase >/dev/null; then FB=firebase; else FB="npx -y firebase-tools@latest"; fi
echo "== Creating rollout for ${COMMIT:0:8} (a few minutes)"
OUT=$($FB apphosting:rollouts:create "$BACKEND" --git-commit "$COMMIT" --project "$PROJECT" --force --non-interactive 2>&1)
RC=$?
echo "$OUT"
if [ $RC != 0 ]; then
  # A push can start a rollout on its own when automatic rollouts are on.
  echo "$OUT" | grep -qiE 'already exists|in progress|409' || fail "firebase rollout (run 'firebase login' if it asks for sign-in)"
  echo "A rollout is already running, waiting for it."
fi

echo "== Checking the site"
OK=1
for path in / /gvpn /delete-account /delete-account/kaaga /delete-account/culicars /delete-account/wob /delete-account/trystdate /delete-account/trystme; do
  c=000
  for _ in $(seq 1 40); do
    c=$(curl -s -o /dev/null -m 25 -w '%{http_code}' "https://mindberzerk.com$path")
    [ "$c" = 200 ] && break; sleep 15
  done
  echo "$c  $path"; [ "$c" = 200 ] || OK=0
done
[ $OK = 1 ] || fail "a page did not answer. Previous version: Firebase console > App Hosting > Rollouts > Roll back"
echo "RESULT: OK - https://mindberzerk.com/delete-account is live"
