# apisix-tutorial

A hands-on, run-it-on-your-laptop tutorial for [Apache APISIX](https://apisix.apache.org/), the open-source API gateway.
Seven small, tested examples take you from "proxy one path" to canary releases and metrics.

## Prerequisites
- Docker (Docker Desktop, OrbStack or Colima) with Compose v2
- Bash 3.2 or newer, GNU Make and curl 7.76 or newer (for `--fail-with-body`)
- Optional `jq` for pretty-printing JSON

No Kubernetes is needed. See [Docker Compose or kind?](#docker-compose-or-kind) below.

## Quick start
```bash
make up                  # etcd + APISIX + demo backends; waits until the Admin API answers
make example N=1         # apply example 1 and run its checks
make test-all            # apply and check all 7 examples
make config              # list routes, services, upstreams, consumers and global rules
make down                # stop and wipe
```

| Port   | What                               |
|--------|------------------------------------|
| `9080` | Gateway (HTTP): send traffic here  |
| `9443` | Gateway (HTTPS)                    |
| `9180` | Admin API: configure APISIX here (key `tutorial-admin-key`) |
| `9091` | Prometheus metrics                 |

## The examples
| #  | Example | Concepts |
|----|---------|----------|
| 01 | [Basic route and upstream](examples/01-basic-route/) | Route, Upstream, matching by path and method |
| 02 | [Load balancing and health checks](examples/02-load-balancing/) | weights, retries, active health checks |
| 03 | [Rewrite and headers](examples/03-rewrite-headers/) | plugins, `proxy-rewrite`, `response-rewrite` |
| 04 | [Key auth](examples/04-key-auth/) | Consumers, `key-auth`, `consumer-restriction` |
| 05 | [Rate limiting](examples/05-rate-limiting/) | `limit-count`, limit keys, 429s |
| 06 | [Canary release](examples/06-canary-traffic-split/) | `traffic-split`, `vars` matching |
| 07 | [Observability](examples/07-observability/) | Global Rules, `prometheus`, `request-id` |

Run commands from the repository root. After `make up`, you can start with any example.
Use a single digit, as in `make example N=4`. Examples 03, 04, 05 and 07 create
the shared `httpbin` upstream if it is missing. Example 07 adds a global rule
that stays active for later requests, including requests to earlier examples.
Use `make reset` to wipe the tutorial configuration and start fresh.

Each example has three files.

- `apply.sh` sends JSON through the [shared curl helpers](scripts/lib.sh).
- `test.sh` makes requests and checks the results.
- `README.md` explains what to look for and what to try next.

Start with **[docs/how-it-works.md](docs/how-it-works.md)** for the mental model.

## Docker Compose or kind?
**Use Docker Compose.** APISIX itself is just NGINX/OpenResty plus etcd, so it runs fine without Kubernetes.
Compose starts in seconds, uses little memory, and keeps the focus on APISIX's own objects (routes, upstreams, plugins).

A kind cluster is useful for learning the **APISIX Ingress Controller**, which turns Kubernetes `Ingress`,
Gateway API `HTTPRoute`, or `ApisixRoute` CRDs into the same APISIX config these examples write directly.
That is a sensible follow-up chapter once these examples make sense. See [docs/PLAN.md](docs/PLAN.md).

## Local use only
This setup is built for learning on your own machine and is **not safe to deploy as is**:
- the Admin API key is hard-coded (`tutorial-admin-key`) and the Admin API accepts connections from anywhere (`allow_admin: 0.0.0.0/0`)
- APISIX runs in `traditional` mode, so traffic nodes also serve the Admin API
- etcd runs as a single node with no auth, no TLS and no volume, so `make down` wipes all config
- there are no TLS certificates, so `:9443` has nothing to serve until you upload one

For a real deployment: use a secret admin key, restrict `allow_admin`, use the `decoupled` mode or the
Ingress Controller, run a 3-node etcd cluster with auth and TLS, and use `redis` for rate-limit counters across nodes.

## Layout
```
docker-compose.yml     etcd, apisix, httpbin, web-v1, web-v2 (+ prometheus with --profile observability)
apisix/config.yaml     APISIX static config: ports, admin key, etcd address
scripts/               shared helpers (lib.sh), wait-for-apisix, show-config
examples/0N-*/         the seven examples
docs/                  how-it-works.md, PLAN.md
```

Pinned version: APISIX `3.21.0`. Try another with `APISIX_VERSION=3.17.0 make up`.
