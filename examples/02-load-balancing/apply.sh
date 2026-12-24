#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

# Weighted round robin: web-v1 gets about 3 of every 4 requests.
# Active health checks probe every node; an unhealthy node is taken out of rotation.
admin PUT /upstreams/web-pool <<'JSON'
{
  "name": "web-pool",
  "type": "roundrobin",
  "nodes": { "web-v1:5678": 3, "web-v2:5678": 1 },
  "retries": 1,
  "timeout": { "connect": 2, "send": 5, "read": 5 },
  "checks": {
    "active": {
      "type": "http",
      "http_path": "/",
      "healthy":   { "interval": 2, "successes": 1 },
      "unhealthy": { "interval": 1, "http_failures": 2, "tcp_failures": 2 }
    }
  }
}
JSON

admin PUT /routes/02-lb <<'JSON'
{
  "name": "02-lb",
  "uri": "/lb",
  "upstream_id": "web-pool"
}
JSON
