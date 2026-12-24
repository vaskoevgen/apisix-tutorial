#!/usr/bin/env bash
# Print the resource types used in this tutorial, plus services.
source "$(dirname "$0")/lib.sh"
for kind in routes services upstreams consumers global_rules; do
  echo "=== ${kind} ==="
  if command -v jq >/dev/null; then
    admin GET "/$kind" | jq .
  else
    admin GET "/$kind"
  fi
done
