#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

wait_until "GET /get" has_status 200 "$GATEWAY/get"
body="$(http -f "$GATEWAY/get")"
expect "httpbin echoed the GET method"         yes "$(yesno grep -Eq '"method": *"GET"' <<<"$body")"
expect "POST /post matches the route"          200 "$(status "$GATEWAY/post" -X POST)"
expect "GET /anything/foo matches the wildcard" 200 "$(status "$GATEWAY/anything/foo")"
expect "DELETE is not in the route's methods"   404 "$(status "$GATEWAY/anything/foo" -X DELETE)"
expect "unknown path has no route"              404 "$(status "$GATEWAY/nope")"
finish
