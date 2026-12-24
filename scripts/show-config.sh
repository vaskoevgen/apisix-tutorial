#!/usr/bin/env bash
# Print everything APISIX currently has in etcd, via the Admin API.
source "$(dirname "$0")/lib.sh"
for kind in routes services upstreams consumers global_rules; do
  echo "=== ${kind} ==="
  if command -v jq >/dev/null; then
    curl -fsS "${ADMIN_URL}/${kind}" -H "X-API-KEY: ${ADMIN_KEY}" | jq .
  else
    curl -fsS "${ADMIN_URL}/${kind}" -H "X-API-KEY: ${ADMIN_KEY}"; echo
  fi
done
