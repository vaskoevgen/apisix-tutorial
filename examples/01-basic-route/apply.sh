#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

# 1. An Upstream is a pool of backend nodes. Define it once, reuse it from many routes.
admin PUT /upstreams/httpbin <<'JSON'
{
  "name": "httpbin",
  "type": "roundrobin",
  "nodes": { "httpbin:8080": 1 }
}
JSON

# 2. A Route matches incoming requests (here: method + path) and sends them to an upstream.
admin PUT /routes/01-basic <<'JSON'
{
  "name": "01-basic",
  "methods": ["GET", "POST"],
  "uris": ["/get", "/post", "/anything/*"],
  "upstream_id": "httpbin"
}
JSON
