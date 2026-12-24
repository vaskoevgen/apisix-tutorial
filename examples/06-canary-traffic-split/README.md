# 06: Canary release with traffic-split

**What you learn:** shifting traffic between versions without touching DNS or the backends, and matching on request attributes with `vars`.

```
             x-canary: true ────────────────────────────▶ web-v2
/canary ─▶ ──┤
             otherwise ──┬── 20% ───────────────────────▶ web-v2
                         └── 80% (route's upstream) ────▶ web-v1
```

## Run
```bash
make example N=6
curl http://127.0.0.1:9080/canary -H 'x-canary: true'
for i in $(seq 10); do curl -s http://127.0.0.1:9080/canary; done
```

## Roll it out
1. Change `"weight": 4` to `1` (50/50) and run `./examples/06-canary-traffic-split/apply.sh`.
2. Remove the second rule and set the route's `upstream_id` to `web-v2`.

Apply each step and repeat the curl loop. Restore the original rules before
running the test again. It checks that all ten header requests reach v2 and
that 70–90 of 100 ordinary requests reach v1.

## Key ideas
- `vars` expressions: `["arg_name","==","x"]` (query arg), `["http_user_agent","~~","Mobile"]` (regex), `["cookie_beta","==","1"]`, `["remote_addr","ipmatch",["10.0.0.0/8"]]`.
- A route's own `vars` field uses the same syntax for matching.
