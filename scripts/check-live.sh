#!/usr/bin/env bash
# Pre-push check: make sure nothing retired or held for the future goes live.
# Run from the repo root:  bash scripts/check-live.sh
# Exits non-zero (and the push must stop) if any check fails.
set -u
cd "$(dirname "$0")/.."
fail=0
HELD='_historical _future _next-push'

live_files() {
  find . -type f \
    -not -path './.git/*' -not -path './_historical/*' -not -path './_future/*' \
    -not -path './_next-push/*' -not -path './scripts/*' -not -name 'CLAUDE.md' \
    -not -name '_routes.json' -not -name '_middleware.js' -not -name '.assetsignore'
}
sum() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
held_sums() { [ -d "$1" ] && find "$1" -type f ! -name 'README.md' | while read -r f; do sum "$f"; done | sort -u; }

# 1. No live file may link to or load anything from the holding folders.
hits=$(live_files | xargs grep -lE '_historical/|_future/|_next-push/' 2>/dev/null || true)
if [ -n "$hits" ]; then
  echo "FAIL: live files reference a holding folder:"; echo "$hits" | sed 's/^/  /'; fail=1
fi

# 2. No live file may be a byte-for-byte copy of a retired file or a file held for the future.
for d in _historical _future; do
  s=$(held_sums "$d")
  [ -z "$s" ] && continue
  while read -r f; do
    echo "$s" | grep -qx "$(sum "$f")" && { echo "FAIL: $f is identical to a file in $d/ — it must not go live"; fail=1; }
  done < <(live_files)
done

# 3. The holding folders must stay blocked from the public site.
if [ -f wrangler.jsonc ]; then
  for d in $HELD scripts CLAUDE.md; do
    grep -qx "$d" .assetsignore 2>/dev/null || { echo "FAIL: $d missing from .assetsignore"; fail=1; }
  done
elif [ -d functions ]; then
  for d in $HELD; do
    grep -q "$d" functions/_middleware.js 2>/dev/null && grep -q "$d" _routes.json 2>/dev/null \
      || { echo "FAIL: $d is not blocked by functions/_middleware.js + _routes.json"; fail=1; }
  done
fi

# 4. Reminder (not a failure): anything still sitting in _next-push/ has not gone live yet.
left=$(find _next-push -type f ! -name 'README.md' 2>/dev/null)
[ -n "$left" ] && { echo "NOTE: still waiting in _next-push/ (not live yet):"; echo "$left" | sed 's/^/  /'; }

[ $fail = 0 ] && echo "OK: nothing retired or held for the future is going live."
exit $fail
