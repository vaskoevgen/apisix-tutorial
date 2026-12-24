#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
ensure_httpbin_upstream

# A Consumer is an API client. Auth plugins work out WHICH consumer sent a request.
admin PUT /consumers <<'JSON'
{
  "username": "alice",
  "plugins": { "key-auth": { "key": "alice-secret-key" } }
}
JSON
admin PUT /consumers <<'JSON'
{
  "username": "bob",
  "plugins": { "key-auth": { "key": "bob-secret-key" } }
}
JSON

# key-auth lets only known consumers through (authentication).
# consumer-restriction narrows that further (authorization): alice is allowed, bob is not.
admin PUT /routes/04-secure <<'JSON'
{
  "name": "04-secure",
  "uri": "/secure/*",
  "upstream_id": "httpbin",
  "plugins": {
    "key-auth": { "header": "apikey", "hide_credentials": true },
    "consumer-restriction": { "whitelist": ["alice"] },
    "proxy-rewrite": { "regex_uri": ["^/secure/(.*)", "/$1"] }
  }
}
JSON
