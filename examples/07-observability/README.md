# 07: Observability: Prometheus metrics, request IDs, global rules

**What you learn:** **Global Rules** (plugins that run on every request) and how to see what the gateway is doing.

## Run
```bash
make example N=7
curl -si http://127.0.0.1:9080/observed/get | grep -i x-request-id
curl -s http://127.0.0.1:9091/apisix/prometheus/metrics | grep -E '^apisix_(http_status|http_latency_count|bandwidth)' | head
```

Useful metrics:
- `apisix_http_status{code,route,...}`: request count by status code and route
- `apisix_http_latency_bucket{type="request|upstream|apisix"}`: where the time goes
- `apisix_upstream_status{name,ip,port}`: health-check state per node (after example 02)
- `apisix_etcd_reachable`, `apisix_nginx_http_current_connections`

## Prometheus UI (optional)
```bash
make observability              # starts Prometheus on :9090, scraping apisix:9091
open http://localhost:9090      # try: sum by (route, code) (rate(apisix_http_status[1m]))
```

## Next steps
- Logging plugins: `http-logger`, `kafka-logger`, `loki-logger`, `file-logger`.
- Tracing: `opentelemetry` or `zipkin`.
