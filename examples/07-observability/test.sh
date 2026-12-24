#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
settle
for _ in $(seq 1 5); do curl -s -o /dev/null "$GATEWAY/observed/get"; done
rid="$(curl -s -D - -o /dev/null "$GATEWAY/observed/get" | tr -d '\r' | awk -F': ' 'tolower($1)=="x-request-id"{print $2}')"
expect "response carries X-Request-Id" yes "$(yesno test -n "$rid")"

# Metrics may be exported on a refresh interval, so poll for up to ~30s.
found=no
for _ in $(seq 1 15); do
  if curl -s http://127.0.0.1:9091/apisix/prometheus/metrics | grep '^apisix_http_status' | grep -q '07-observed'; then
    found=yes; break
  fi
  sleep 2
done
expect "per-route status metric for 07-observed" yes "$found"
finish
