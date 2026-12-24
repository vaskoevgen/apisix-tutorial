# Plan

## Goal
Run APISIX locally, understand how it works, and have 5–7 working config examples.

## Decision: Docker Compose, not kind
| | Docker Compose | kind (Kubernetes in Docker) |
|---|---|---|
| Role in this tutorial | starts the gateway and backends | optional for a later Kubernetes chapter |
| Startup / resources | seconds, ~300 MB | minutes, ~2 GB+ |
| What you learn | APISIX's own model: routes, upstreams, plugins, etcd | the above **plus** Ingress Controller, CRDs and Gateway API |
| Debuggability | `curl` the Admin API, read etcd directly | an extra controller layer to reason about |

APISIX is not Kubernetes-specific. Learn the core model on Compose first. Add kind only to learn
the Ingress Controller, which is a translation layer onto the same objects.

## Phase 1: core tutorial (done in this repo)
- [x] `docker-compose.yml`: etcd + APISIX 3.21 (traditional mode) + httpbin + two http-echo versions
- [x] `apisix/config.yaml`: Admin API key, etcd and Prometheus export
- [x] `Makefile` + `scripts/`: `up`, `down`, `reset`, `example N=`, `test-all`, `config`
- [x] `docs/how-it-works.md`: architecture, objects, request lifecycle, deployment modes
- [x] 7 examples, each with `apply.sh`, `test.sh` and `README.md`
  1. basic route + upstream
  2. load balancing + health checks
  3. proxy-rewrite / response-rewrite
  4. key-auth + consumers + consumer-restriction
  5. limit-count rate limiting
  6. traffic-split canary
  7. global rules + prometheus + request-id
- [x] Verify end to end on a running Docker (`make up && make test-all`): all 7 pass on APISIX 3.21.0

## Phase 2: optional follow-ups
- Standalone (declarative YAML) mode: the same examples as one `apisix.yaml`, no etcd
- JWT auth and `openid-connect` with a local Keycloak
- Grafana dashboard on top of the Prometheus profile
- HTTPS: upload a self-signed cert through `/ssls` and test on `:9443`
- **kind chapter**: install APISIX + Ingress Controller with Helm, then re-express examples 01, 04 and 06 as Gateway API `HTTPRoute` / `ApisixRoute`
