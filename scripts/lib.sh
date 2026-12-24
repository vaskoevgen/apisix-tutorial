#!/usr/bin/env bash
# Shared helpers for the example scripts.
set -euo pipefail

ADMIN_URL="${APISIX_ADMIN_URL:-http://127.0.0.1:9180/apisix/admin}"
ADMIN_KEY="${APISIX_ADMIN_KEY:-tutorial-admin-key}"
# shellcheck disable=SC2034 # Used by the test scripts that source this file.
GATEWAY="${APISIX_GATEWAY:-http://127.0.0.1:9080}"

http() { curl -sS --connect-timeout 2 --max-time 8 "$@"; }

# admin METHOD PATH [JSON on stdin]
#   admin PUT /routes/1 <<'JSON' ... JSON
#   admin GET /routes
admin() {
  local method="$1" path="$2" response
  echo "→ ${method} /apisix/admin${path}" >&2
  if [[ "$method" == "PUT" || "$method" == "POST" || "$method" == "PATCH" ]]; then
    if ! response="$(http --fail-with-body -X "$method" "${ADMIN_URL}${path}" \
      -H "X-API-KEY: ${ADMIN_KEY}" -H 'Content-Type: application/json' \
      --data-binary @-)"; then
      printf '%s\n' "$response" >&2
      return 1
    fi
  else
    http --fail-with-body -X "$method" "${ADMIN_URL}${path}" -H "X-API-KEY: ${ADMIN_KEY}" || return 1
    echo
  fi
}

# status URL [curl args...]: prints only the HTTP status code
status() { http -o /dev/null -w '%{http_code}' "$@"; }

# Examples that reuse the upstream from 01 can also run on an empty gateway.
ensure_httpbin_upstream() {
  local code
  code="$(status "$ADMIN_URL/upstreams/httpbin" -H "X-API-KEY: $ADMIN_KEY")"
  case "$code" in
    200) return 0 ;;
    404) put_httpbin_upstream ;;
    *) echo "Cannot check httpbin upstream (HTTP $code)" >&2; return 1 ;;
  esac
}

put_httpbin_upstream() {
  admin PUT /upstreams/httpbin <<'JSON'
{
  "name": "httpbin",
  "type": "roundrobin",
  "nodes": { "httpbin:8080": 1 }
}
JSON
}

# Read a response header from curl -D - output.
header() { awk -v name="$1" 'tolower($1) == tolower(name) ":" {sub(/\r$/, "", $2); print $2}'; }

# yesno CMD...: prints yes if the command succeeds, otherwise no
yesno() { if "$@" >/dev/null 2>&1; then echo yes; else echo no; fi; }

FAILED=0
# expect LABEL EXPECTED ACTUAL
expect() {
  if [[ "$2" == "$3" ]]; then echo "  ✔ $1 (got $3)"; else echo "  ✘ $1: expected $2, got $3"; FAILED=1; fi
}
finish() { if [[ "$FAILED" == 0 ]]; then echo "PASS"; else echo "FAIL"; exit 1; fi; }

# APISIX workers pick up changes asynchronously. Retry readiness, not assertions.
wait_until() {
  local label="$1" deadline=$((SECONDS + 30))
  shift
  until "$@"; do
    if (( SECONDS >= deadline )); then
      echo "Timed out waiting for $label" >&2
      return 1
    fi
    sleep 1
  done
}

has_status() {
  local expected="$1" actual
  shift
  actual="$(status "$@")" && [[ "$actual" == "$expected" ]]
}

# Count only successful responses with an exact http-echo body. Workers have
# separate round-robin state, so allow a little variation around the target.
check_distribution() {
  local url="$1" target="$2" v1=0 v2=0 reply i
  for ((i = 1; i <= 100; i++)); do
    reply="$(http -w '%{http_code}' "$url")"
    case "$reply" in
      $'hello from web-v1\n200') v1=$((v1 + 1)) ;;
      $'hello from web-v2\n200') v2=$((v2 + 1)) ;;
      *) echo "Unexpected response on request $i: $reply" >&2; return 1 ;;
    esac
  done
  echo "  web-v1: $v1  web-v2: $v2  (target $target / $((100 - target)))"
  expect "all responses accounted for" 100 "$((v1 + v2))"
  if (( v1 < target - 10 || v1 > target + 10 )); then
    echo "Expected v1 share within 10 percentage points of $target%" >&2
    return 1
  fi
}
