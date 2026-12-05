#!/usr/bin/env bash
# Post-deploy smoke check for the live site.
# Usage: .github/scripts/smoke-check.sh [site-url] [dist-dir]
# Passes when the live site serves the same JS bundle as the local build in
# dist/, key pages return 200 with the app shell, the bundle loads, and one
# media file from the Cloud Storage bucket is reachable.
set -euo pipefail

SITE="${1:-https://jaclyn-portfolio-20d22.web.app}"
DIST="${2:-dist}"
PAGES=(/ /project/modern-sprout /project/nocturne /project/arlo)

expected=$(grep -oE '/assets/index-[A-Za-z0-9_-]+\.js' "$DIST/index.html" | head -n1)
[ -n "$expected" ] || { echo "::error::No index bundle found in $DIST/index.html"; exit 1; }

# Firebase can take a few seconds to switch the release over.
live=""
for _ in $(seq 1 12); do
  live=$(curl -fsSL --max-time 20 -H 'Cache-Control: no-cache' "$SITE/" \
    | grep -oE '/assets/index-[A-Za-z0-9_-]+\.js' | head -n1 || true)
  [ "$live" = "$expected" ] && break
  sleep 5
done
if [ "$live" != "$expected" ]; then
  echo "::error::Live site serves '${live:-nothing}', expected '$expected' from this build"
  exit 1
fi
echo "ok   bundle $expected is live"

fail=0
for path in "${PAGES[@]}"; do
  body=$(mktemp)
  code=$(curl -sS -o "$body" -w '%{http_code}' --max-time 20 "$SITE$path" || echo 000)
  if [ "$code" = 200 ] && grep -q '<div id="root">' "$body"; then
    echo "ok   $code $path"
  else
    echo "::error::$path returned $code or has no app shell"
    fail=1
  fi
  rm -f "$body"
done

code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 "$SITE$expected" || echo 000)
if [ "$code" = 200 ]; then echo "ok   $code $expected"; else echo "::error::bundle returned $code"; fail=1; fi

media=$(grep -ohE 'https://storage\.googleapis\.com/jaclyn-portfolio-20d22-media/[^"'"'"' )]+\.(webp|jpg|png)' "$DIST"/assets/index-*.js | head -n1 || true)
if [ -n "$media" ]; then
  code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 -I "$media" || echo 000)
  if [ "$code" = 200 ]; then echo "ok   $code media ${media##*/}"; else echo "::error::media $media returned $code"; fail=1; fi
fi

exit "$fail"
