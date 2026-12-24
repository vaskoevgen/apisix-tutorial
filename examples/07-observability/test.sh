#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

metrics_url="${APISIX_METRICS_URL:-http://127.0.0.1:9091/apisix/prometheus/metrics}"

# Sum successful requests across all upstream nodes, regardless of label order.
success_count() {
  http -f "$metrics_url" | awk '
    /^apisix_http_status\{/ && /[,{]route="07-observed"/ && /[,{]code="200"/ { total += $2 }
    END { printf "%.0f\n", total }
  '
}

read_baseline() { before="$(success_count)"; }
counter_increased() { current="$(success_count)" && (( current >= before + 5 )); }

wait_until "GET /observed/get" has_status 200 "$GATEWAY/observed/get"
wait_until "a readable metrics snapshot" read_baseline
for i in {1..5}; do
  headers="$(http -D - -o /dev/null "$GATEWAY/observed/get")"
  expect "observed request $i" 200 "$(awk 'NR == 1 {print $2}' <<<"$headers")"
done
rid="$(header X-Request-Id <<<"$headers")"
expect "response carries X-Request-Id" yes "$(yesno test -n "$rid")"

# A global request-id plugin runs even when no route matches.
other="$(http -D - -o /dev/null "$GATEWAY/no-such-route" | header X-Request-Id)"
expect "unmatched path also carries X-Request-Id" yes "$(yesno test -n "$other")"

# The exporter refreshes asynchronously. Old samples alone cannot pass.
wait_until "five new HTTP 200s for 07-observed" counter_increased
echo "  HTTP 200 counter for 07-observed: $before → $current"
finish
