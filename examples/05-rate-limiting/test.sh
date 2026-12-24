#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
settle
codes=""
for _ in 1 2 3 4 5; do codes+="$(status "$GATEWAY/limited") "; done
echo "  status codes: $codes"
expect "first 3 allowed, next 2 rejected" "200 200 200 429 429 " "$codes"
echo "  waiting 11s for the window to reset..."
sleep 11
expect "allowed again after the window" 200 "$(status "$GATEWAY/limited")"
finish
