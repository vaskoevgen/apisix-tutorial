#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
settle
body="$(curl -s "$GATEWAY/api/v1/headers")"
expect "/api/v1/headers is rewritten to /headers" 200 "$(status "$GATEWAY/api/v1/headers")"
expect "upstream saw the X-Tutorial header"       yes "$(yesno grep -qi '"X-Tutorial"' <<<"$body")"
expect "User-Agent was removed"                   no  "$(yesno grep -qi '"User-Agent"' <<<"$body")"
hdr="$(curl -s -D - -o /dev/null "$GATEWAY/api/v1/get" | tr -d '\r' | awk -F': ' 'tolower($1)=="x-powered-by"{print $2}')"
expect "client got the X-Powered-By header" apisix-tutorial "$hdr"
finish
