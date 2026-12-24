# 03: Path rewrite and header manipulation

**What you learn:** how plugins change a request and its response. A plugin can run in one or more phases.

```
GET /api/v1/headers ─▶ proxy-rewrite ─▶ GET /headers + X-Tutorial ─▶ httpbin
client ◀── + X-Powered-By ◀── response-rewrite ◀───────────────────── httpbin
```

## Run
```bash
make example N=3
curl -i http://127.0.0.1:9080/api/v1/headers
```

## Key ideas
- `regex_uri` is `[pattern, replacement]`; use `uri` instead to set a fixed path.
- Header values can use NGINX variables (`$remote_addr`, `$http_x_foo`, `$request_id`, ...).
- `proxy-rewrite` runs in rewrite. `response-rewrite` can handle both response headers and the body. Within a phase and scope, higher **priority** runs first regardless of JSON order.
- Ask APISIX for a plugin's schema:
  `curl -s http://127.0.0.1:9180/apisix/admin/schema/plugins/proxy-rewrite -H 'X-API-KEY: tutorial-admin-key' | jq`
