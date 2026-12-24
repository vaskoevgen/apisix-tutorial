# How APISIX works

## The big picture
```
                      ┌──────────────────────── APISIX node ───────────────────────┐
  client ──:9080────▶ │ NGINX/OpenResty worker                                     │ ──▶ upstream nodes
                      │   1. match a Route (radix tree on host/uri/method/vars)    │     (httpbin, web-v1…)
                      │   2. run plugins, phase by phase                           │
                      │   3. pick an upstream node (balancer + health checks)      │
                      │                                                            │
  you ───:9180──────▶ │ Admin API ── writes JSON ──┐                               │
                      └────────────────────────────┼───────────────────────────────┘
                                                   ▼                ▲ watch (push, ms latency)
                                                 etcd ──────────────┘
```

- **Data plane**: NGINX + LuaJIT (OpenResty). Each worker keeps all config **in memory**, so there is no database call on the request path.
- **Config store**: etcd. The Admin API validates your JSON against a schema and writes it to etcd under `/apisix/...`.
  Every APISIX node **watches** etcd and hot-reloads the change within milliseconds, with no NGINX reload.
- **Static config**: `apisix/config.yaml` covers ports, the admin key, the etcd address and plugin attributes. It is read only at startup.

That split is the key idea: **`config.yaml` = how the process runs; etcd = what traffic does.**

## The objects
| Object        | Admin API path            | What it is |
|---------------|---------------------------|------------|
| Route         | `/apisix/admin/routes`    | Match rules (uri, methods, host, vars) → plugins + upstream. The entry point. |
| Upstream      | `/apisix/admin/upstreams` | A pool of nodes plus balancer type, health checks, retries and timeouts. |
| Service       | `/apisix/admin/services`  | Shared plugins + upstream that many routes can bind to (`service_id`). |
| Consumer      | `/apisix/admin/consumers` | An API client. Auth plugins map a credential to a consumer; consumer plugins then apply. |
| Global Rule   | `/apisix/admin/global_rules` | Plugins that run on every request. |
| Plugin Config | `/apisix/admin/plugin_configs` | A reusable bundle of plugins (`plugin_config_id`). |
| SSL           | `/apisix/admin/ssls`      | Certificates, selected by SNI. |

When the same plugin is configured in several places, the more specific one wins:
**Consumer > Route > Plugin Config > Service**, and Global Rules run in addition.

## Life of a request
1. **Match**: APISIX finds the route by host, uri, method and `vars`; `priority` breaks ties. No match → `404 {"error_msg":"404 Route Not Found"}`.
2. **rewrite phase**: e.g. `proxy-rewrite`, and auth plugins (`key-auth`, `jwt-auth`) that identify the consumer.
3. **access phase**: e.g. `consumer-restriction`, `limit-count`, `limit-req`, `traffic-split`, `ip-restriction`.
4. **balancer**: the upstream picks a healthy node (roundrobin, chash, least_conn, ewma), with retries on failure.
5. **header_filter / body_filter**: e.g. `response-rewrite`, `cors`.
6. **log phase**: e.g. `prometheus`, `http-logger`, `kafka-logger`.

Within a phase, plugins run by **priority** (higher first), regardless of their order in your JSON.
List them with `curl -s 'http://127.0.0.1:9180/apisix/admin/plugins?all=true' -H 'X-API-KEY: tutorial-admin-key'`.

## Deployment modes
| Mode | Config source | When |
|------|---------------|------|
| `traditional` (this tutorial) | etcd, via the Admin API | Simplest; one process does both jobs. |
| `decoupled` | etcd; separate `control_plane` and `data_plane` nodes | Production: the Admin API is not exposed on traffic nodes. |
| `standalone` | `conf/apisix.yaml` file (or the Admin API in memory in newer versions) | GitOps, no etcd. The file is reloaded when it changes. |
| Ingress Controller | Kubernetes CRDs / Gateway API → the controller writes APISIX config | When you run on Kubernetes. |

The objects and plugins are identical across modes. Only **where the JSON/YAML lives** changes,
which is why everything you learn here carries over to Kubernetes.

## Poking around
```bash
make config                                                           # everything configured
curl -s http://127.0.0.1:9180/apisix/admin/routes/01-basic -H 'X-API-KEY: tutorial-admin-key' | jq
docker compose exec etcd etcdctl get /apisix --prefix --keys-only     # the raw keys in etcd
docker compose logs -f apisix                                         # access and error logs
```
