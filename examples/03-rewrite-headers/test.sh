#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

wait_until "GET /api/v1/headers" has_status 200 "$GATEWAY/api/v1/headers"
body="$(http -f "$GATEWAY/api/v1/headers" | tr -d '[:space:]')"
expect "upstream saw X-Tutorial: apisix" yes "$(yesno grep -Fi '"X-Tutorial":["apisix"]' <<<"$body")"
expect "User-Agent was removed" no "$(yesno grep -qi '"User-Agent"' <<<"$body")"
body="$(http -f "$GATEWAY/api/v1/get")"
expect "upstream URL has path /get" yes "$(yesno grep -Eq '"url": *"https?://[^/]+/get"' <<<"$body")"
hdr="$(http -f -D - -o /dev/null "$GATEWAY/api/v1/get" | header X-Powered-By)"
expect "client got the X-Powered-By header" apisix-tutorial "$hdr"
finish
