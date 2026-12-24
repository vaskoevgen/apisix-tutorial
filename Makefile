SHELL := /bin/bash
EXAMPLES := $(sort $(wildcard examples/0*))

.PHONY: help up observability down reset logs config example test-all
help: ## Show targets
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-14s %s\n", $$1, $$2}'

up: ## Start APISIX, etcd and the demo backends
	docker compose up -d
	@./scripts/wait-for-apisix.sh

observability: ## Also start Prometheus on :9090 (for example 07)
	docker compose --profile observability up -d
	@./scripts/wait-for-apisix.sh

down: ## Stop everything (etcd has no volume, so all config is wiped)
	docker compose --profile observability down

reset: down up ## Fresh, empty gateway

logs: ## Tail APISIX logs
	docker compose logs -f apisix

config: ## Print all routes, upstreams, consumers and global rules
	@./scripts/show-config.sh

example: ## Apply and test one example: make example N=3
	@test -n "$(N)" || (echo "usage: make example N=1..7"; exit 1)
	@d=$$(ls -d examples/0$(N)-* | head -1); echo "### $$d"; $$d/apply.sh && $$d/test.sh

test-all: ## Apply and test every example in order
	@set -e; for d in $(EXAMPLES); do echo "### $$d"; $$d/apply.sh; $$d/test.sh; done
