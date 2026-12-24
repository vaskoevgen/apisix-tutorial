# 03: Path rewrite and header manipulation

**What you learn:** your first **plugins**. A plugin attaches to a route (or to a service, a consumer, or a global rule) and runs at a fixed phase of the request.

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
- Each plugin's **priority** decides the order plugins run in, not their order in your JSON.
- Ask APISIX for a plugin's schema:
  `curl -s http://127.0.0.1:9180/apisix/admin/schema/plugins/proxy-rewrite -H 'X-API-KEY: tutorial-admin-key' | jq`
