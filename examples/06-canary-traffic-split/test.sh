#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

wait_until "GET /canary" has_status 200 "$GATEWAY/canary"
for i in {1..10}; do
  reply="$(http -f "$GATEWAY/canary" -H 'x-canary: true')"
  expect "canary request $i reaches v2" "hello from web-v2" "$reply"
done
check_distribution "$GATEWAY/canary" 80
finish
