# 02: Load balancing and health checks

**What you learn:** weighted balancing across nodes, retries and timeouts, and active health checks.

```
                        ┌──(weight 3)──▶ web-v1:5678
client ─▶ /lb ─▶ APISIX ┤
                        └──(weight 1)──▶ web-v2:5678
```

## Run
```bash
make example N=2
for i in $(seq 10); do curl -s http://127.0.0.1:9080/lb; done
```

## Watch the health check work
The upstream retries once, so successful requests alone cannot tell you when
APISIX has stopped sending traffic to a failed node. Enable the metrics from
example 07 to observe the health checker directly. The Prometheus UI is optional.

```bash
make example N=7
pool_health() {
  curl -fsS http://127.0.0.1:9091/apisix/prometheus/metrics |
    grep '^apisix_upstream_status{.*web-pool'
}
pool_health                     # both nodes should show 1
docker compose pause web-v2     # retain its IP but stop answering probes
```

Run `pool_health` every few seconds until one node shows `0`. The checker needs
three timeouts by default. The two-failure thresholds in [apply.sh](apply.sh)
apply to HTTP failures and TCP failures. The metrics also take time to refresh.

```bash
for i in $(seq 10); do curl -fsS http://127.0.0.1:9080/lb; done  # only web-v1
docker compose unpause web-v2
pool_health                     # repeat until both nodes show 1 again
```

Always unpause `web-v2` before running the balancing or canary tests again.
The distribution test allows a margin of 10 percentage points around 75% for v1
because each worker keeps its own round-robin state.

## Things to try
- `"type": "chash", "hash_on": "header", "key": "x-user"`: sticky routing by a header.
- `"type": "least_conn"`, or `"type": "ewma"` (picks the lowest-latency node).
