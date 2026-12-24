#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

# The readiness probe spends quota too. Count it as request one if this is
# a fresh window. Otherwise wait out any traffic from a previous run.
probe_limit() {
  headers="$(http -D - -o /dev/null "$GATEWAY/limited")" || return 1
  code="$(awk 'NR == 1 {print $2}' <<<"$headers")"
  [[ "$code" == 200 || "$code" == 429 ]]
}

wait_until "the rate-limited route" probe_limit
if [[ "$(header X-RateLimit-Remaining <<<"$headers")" != 2 ]]; then
  echo "  waiting for a fresh 10s window..."
  sleep 11
  probe_limit
fi
expect "quota per window" 3 "$(header X-RateLimit-Limit <<<"$headers")"
expect "first request leaves two" 2 "$(header X-RateLimit-Remaining <<<"$headers")"
codes="$code"
for _ in 2 3 4 5; do codes+=" $(status "$GATEWAY/limited")"; done
expect "first 3 allowed, next 2 rejected" "200 200 200 429 429" "$codes"
echo "  waiting 11s for the window to reset..."
sleep 11
expect "allowed again after the window" 200 "$(status "$GATEWAY/limited")"
finish
