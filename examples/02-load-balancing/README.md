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
```bash
docker compose stop web-v2                                       # take a node down
for i in $(seq 10); do curl -s http://127.0.0.1:9080/lb; done    # all web-v1, no errors
docker compose start web-v2                                      # rejoins after a healthy probe
```
`docker compose logs apisix | grep -i unhealthy` shows the checker marking the node down.

## Things to try
- `"type": "chash", "hash_on": "header", "key": "x-user"`: sticky routing by a header.
- `"type": "least_conn"`, or `"type": "ewma"` (picks the lowest-latency node).
