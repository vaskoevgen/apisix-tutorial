#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
settle
expect "GET /get is proxied to httpbin"         200 "$(status "$GATEWAY/get")"
expect "GET /anything/foo matches the wildcard" 200 "$(status "$GATEWAY/anything/foo")"
expect "DELETE is not in the route's methods"   404 "$(status "$GATEWAY/anything/foo" -X DELETE)"
expect "unknown path has no route"              404 "$(status "$GATEWAY/nope")"
finish
