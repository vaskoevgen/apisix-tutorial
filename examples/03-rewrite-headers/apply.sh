#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
ensure_httpbin_upstream

# The public path /api/v1/... is rewritten to httpbin's own /... path.
# proxy-rewrite changes the request sent TO the upstream;
# response-rewrite changes the response sent back TO the client.
admin PUT /routes/03-rewrite <<'JSON'
{
  "name": "03-rewrite",
  "uri": "/api/v1/*",
  "upstream_id": "httpbin",
  "plugins": {
    "proxy-rewrite": {
      "regex_uri": ["^/api/v1/(.*)", "/$1"],
      "headers": {
        "set":    { "X-Tutorial": "apisix", "X-Client-IP": "$remote_addr" },
        "remove": ["User-Agent"]
      }
    },
    "response-rewrite": {
      "headers": {
        "set": { "X-Powered-By": "apisix-tutorial" }
      }
    }
  }
}
JSON
