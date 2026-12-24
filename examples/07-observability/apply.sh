#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
ensure_httpbin_upstream

# A Global Rule runs its plugins on EVERY request, on every route.
#   prometheus: exports metrics on :9091/apisix/prometheus/metrics
#   request-id: tags every request with X-Request-Id (sent upstream and back to the client)
admin PUT /global_rules/observability <<'JSON'
{
  "plugins": {
    "prometheus": {},
    "request-id": { "header_name": "X-Request-Id", "include_in_response": true }
  }
}
JSON

# A simple route to generate traffic (routes from earlier examples are observed too).
admin PUT /routes/07-observed <<'JSON'
{
  "name": "07-observed",
  "uri": "/observed/*",
  "upstream_id": "httpbin",
  "plugins": { "proxy-rewrite": { "regex_uri": ["^/observed/(.*)", "/$1"] } }
}
JSON
