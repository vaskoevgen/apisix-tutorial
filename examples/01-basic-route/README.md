# 01: Basic route and upstream

**What you learn:** the two core objects: an **Upstream** (where traffic goes) and a **Route** (which requests go there).

```
client ──GET /get──▶ APISIX :9080 ──route "01-basic" matches──▶ upstream "httpbin" ──▶ httpbin:8080
```

## Run
```bash
make example N=1
curl -i http://127.0.0.1:9080/anything/hello
```
httpbin echoes back the request it received. Look at the `X-Forwarded-*` headers APISIX added.

## Things to try
- See the stored object: `curl -s http://127.0.0.1:9180/apisix/admin/routes/01-basic -H 'X-API-KEY: tutorial-admin-key' | jq`
- Remove `"POST"` from `methods`, re-run `./apply.sh`, then `curl -X POST http://127.0.0.1:9080/post`. You now get a 404, with no restart.
- Inline the upstream: replace `upstream_id` with `"upstream": {"type":"roundrobin","nodes":{"httpbin:8080":1}}`.

## Key ideas
- A route **matches** on `uri`/`uris` (exact, or prefix with a trailing `*`), `methods`, `host`/`hosts`, `vars` and `priority`.
- The Admin API writes changes to etcd. Every APISIX node watches etcd and applies a change within milliseconds.
