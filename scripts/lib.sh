#!/usr/bin/env bash
# Shared helpers for the example scripts.
set -euo pipefail

ADMIN_URL="${APISIX_ADMIN_URL:-http://127.0.0.1:9180/apisix/admin}"
ADMIN_KEY="${APISIX_ADMIN_KEY:-tutorial-admin-key}"
GATEWAY="${APISIX_GATEWAY:-http://127.0.0.1:9080}"

# admin METHOD PATH [JSON on stdin]
#   admin PUT /routes/1 <<'JSON' ... JSON
#   admin GET /routes
admin() {
  local method="$1" path="$2"
  echo "→ ${method} /apisix/admin${path}" >&2
  if [[ "$method" == "PUT" || "$method" == "POST" || "$method" == "PATCH" ]]; then
    curl -fsS -X "$method" "${ADMIN_URL}${path}" \
      -H "X-API-KEY: ${ADMIN_KEY}" -H 'Content-Type: application/json' \
      --data-binary @- >/dev/null
  else
    curl -fsS -X "$method" "${ADMIN_URL}${path}" -H "X-API-KEY: ${ADMIN_KEY}"
    echo
  fi
}

# status URL [curl args...]: prints only the HTTP status code
status() { local url="$1"; shift; curl -s -o /dev/null -w '%{http_code}' "$url" "$@"; }

# yesno CMD...: prints yes if the command succeeds, otherwise no
yesno() { if "$@" >/dev/null 2>&1; then echo yes; else echo no; fi; }

FAILED=0
# expect LABEL EXPECTED ACTUAL
expect() {
  if [[ "$2" == "$3" ]]; then echo "  ✔ $1 (got $3)"; else echo "  ✘ $1: expected $2, got $3"; FAILED=1; fi
}
finish() { if [[ "$FAILED" == 0 ]]; then echo "PASS"; else echo "FAIL"; exit 1; fi; }

# APISIX picks up config from etcd asynchronously; give it a moment.
settle() { sleep "${1:-1}"; }
