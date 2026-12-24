#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
ensure_httpbin_upstream

# Fixed window: at most 3 requests per 10 seconds per client IP.
# policy "local" counts in this node's memory; "redis" / "redis-cluster" share the count across nodes.
admin PUT /routes/05-limited <<'JSON'
{
  "name": "05-limited",
  "uri": "/limited",
  "upstream_id": "httpbin",
  "plugins": {
    "limit-count": {
      "count": 3,
      "time_window": 10,
      "key_type": "var",
      "key": "remote_addr",
      "policy": "local",
      "rejected_code": 429,
      "rejected_msg": "slow down: 3 requests per 10s",
      "show_limit_quota_header": true
    },
    "proxy-rewrite": { "uri": "/get" }
  }
}
JSON
