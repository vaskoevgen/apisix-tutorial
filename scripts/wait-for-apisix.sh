#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
echo -n "Waiting for the APISIX Admin API"
for _ in $(seq 1 60); do
  if curl -fsS -o /dev/null "${ADMIN_URL}/routes" -H "X-API-KEY: ${ADMIN_KEY}" 2>/dev/null; then
    echo " ready."; exit 0
  fi
  echo -n "."; sleep 2
done
echo; echo "APISIX did not become ready; check: docker compose logs apisix" >&2; exit 1
