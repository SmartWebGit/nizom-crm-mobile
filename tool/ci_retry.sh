#!/usr/bin/env bash
# Runs a build in CI and starts it again, up to 3 times, only when it failed on a download
# (Maven answering 429 or 5xx, a broken NDK zip). Any other failure stops at once.
# Usage: bash tool/ci_retry.sh flutter build apk --release
set -uo pipefail

downloads='Received status code (429|5[0-9][0-9])|Could not (GET|HEAD) |Error reading Zip content'
downloads+='|preparing SDK package|Connection reset|(Read|Connect) timed out'
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

for attempt in 1 2 3; do
  "$@" 2>&1 | tee "$log"
  status=${PIPESTATUS[0]}
  [ "$status" = 0 ] && exit 0
  [ "$attempt" = 3 ] && break
  grep -qE "$downloads" "$log" || break
  echo "::warning::A download failed (attempt $attempt of 3), trying again."
  sleep $((attempt * ${CI_RETRY_WAIT:-30}))
done
exit "$status"
