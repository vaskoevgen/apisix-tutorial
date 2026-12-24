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
                                                   ▼                ▲ watch for changes
                                                 etcd ──────────────┘
```

- **Data plane**: NGINX + LuaJIT (OpenResty). Each worker keeps all config **in memory**, so there is no database call on the request path.
- **Config store**: etcd. The Admin API validates your JSON against a schema and writes it to etcd under `/apisix/...`.
  APISIX workers **watch** etcd and pick up changes asynchronously, with no NGINX reload.
  A successful Admin API write can precede the change becoming visible at the gateway.
- **Static config**: `apisix/config.yaml` covers ports, the admin key, the etcd address and plugin attributes. It is read only at startup.

That split is the key idea: **`config.yaml` = how the process runs; etcd = what traffic does.**

## The objects
| Object        | Admin API path            | What it is |
|---------------|---------------------------|------------|
| Route         | `/apisix/admin/routes`    | Match rules (uri, methods, host, vars) → plugins + upstream. The entry point. |
| Upstream      | `/apisix/admin/upstreams` | A pool of nodes plus balancer type, health checks, retries and timeouts. |
| Service       | `/apisix/admin/services`  | Shared plugins + upstream that many routes can bind to (`service_id`). |
| Consumer      | `/apisix/admin/consumers` | An API client. Auth plugins map a credential to a consumer; consumer plugins then apply. |
| Consumer Group | `/apisix/admin/consumer_groups` | Shared plugins for consumers that reference the group with `group_id`. |
| Global Rule   | `/apisix/admin/global_rules` | Plugins that run on every request. |
| Plugin Config | `/apisix/admin/plugin_configs` | A reusable bundle of plugins (`plugin_config_id`). |
| SSL           | `/apisix/admin/ssls`      | Certificates, selected by SNI. |

When several local objects configure the same plugin, APISIX uses one configuration.
The order of precedence is **Consumer > Consumer Group > Route > Plugin Config > Service**.
A global instance runs separately, even when the same plugin is configured locally.

## Life of a request
1. **Match**: APISIX finds the route by host, uri, method and `vars`; `priority` breaks ties. No match → `404 {"error_msg":"404 Route Not Found"}`.
2. **rewrite phase**: e.g. `proxy-rewrite`, and auth plugins (`key-auth`, `jwt-auth`) that identify the consumer.
3. **access phase**: e.g. `consumer-restriction`, `limit-count`, `limit-req`, `traffic-split`, `ip-restriction`.
4. **balancer**: the upstream picks a healthy node (roundrobin, chash, least_conn, ewma), with retries on failure.
5. **header_filter / body_filter**: e.g. `response-rewrite`, `cors`.
6. **log phase**: e.g. `prometheus`, `http-logger`, `kafka-logger`.

On a matched HTTP route, APISIX runs global rewrite handlers, local rewrite handlers,
global access handlers, then local access handlers. A handler can end the request early.
For example, a missing key in example 04 returns 401 before the access checks run.

Within each phase and scope, higher **priority** runs first. JSON order has no effect.
`_meta.priority` changes the order within that group. A plugin can handle multiple phases.
For example, `request-id` sets the request header in rewrite and the response header in header_filter.
List enabled HTTP plugins in default priority order with
`curl -s http://127.0.0.1:9180/apisix/admin/plugins/list -H 'X-API-KEY: tutorial-admin-key'`.

## Deployment modes
| Mode | Config source | When |
|------|---------------|------|
| `traditional` (this tutorial) | etcd, via the Admin API | Simplest; one process does both jobs. |
| `decoupled` | etcd; separate `control_plane` and `data_plane` nodes | Production: the Admin API is not exposed on traffic nodes. |
| `standalone` | `conf/apisix.yaml`, `conf/apisix.json`, or in-memory configuration via the Standalone Admin API | Run without etcd. Choose file-driven or API-driven configuration. |

In [API-driven standalone mode](https://apisix.apache.org/docs/apisix/3.21/deployment-modes/),
`PUT /apisix/admin/configs` replaces the full configuration. The individual resource
writes in these examples target the traditional Admin API.

The **APISIX Ingress Controller** is a Kubernetes integration. It translates resources
such as `HTTPRoute` and `ApisixRoute` into APISIX configuration.

## Poking around
```bash
make config                                                           # tutorial resources and services
curl -s http://127.0.0.1:9180/apisix/admin/routes/01-basic -H 'X-API-KEY: tutorial-admin-key' | jq
docker compose exec etcd etcdctl get /apisix --prefix --keys-only     # the raw keys in etcd
docker compose logs -f apisix                                         # access and error logs
```
