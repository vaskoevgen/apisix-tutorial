#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
wait_until "authenticated GET /secure/headers" has_status 200 "$GATEWAY/secure/headers" -H 'apikey: alice-secret-key'
expect "no key: rejected"                 401 "$(status "$GATEWAY/secure/headers")"
expect "wrong key: rejected"              401 "$(status "$GATEWAY/secure/headers" -H 'apikey: nope')"
expect "alice's key: allowed"             200 "$(status "$GATEWAY/secure/headers" -H 'apikey: alice-secret-key')"
expect "bob's key: valid but not allowed" 403 "$(status "$GATEWAY/secure/headers" -H 'apikey: bob-secret-key')"
body="$(http -f "$GATEWAY/secure/headers" -H 'apikey: alice-secret-key' | tr -d '[:space:]')"
expect "upstream sees alice's identity" yes "$(yesno grep -Fi '"X-Consumer-Username":["alice"]' <<<"$body")"
expect "upstream never sees the api key"  no  "$(yesno grep -qi 'alice-secret-key' <<<"$body")"
finish
