SHELL := /bin/bash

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

reset: down ## Fresh, empty gateway
	@$(MAKE) up

logs: ## Tail APISIX logs
	docker compose logs -f apisix

config: ## Print routes, services, upstreams, consumers and global rules
	@./scripts/show-config.sh

example: ## Apply and test one example: make example N=3
	@case "$$N" in [1-7]) ;; *) echo "usage: make example N=1..7" >&2; exit 1 ;; esac; \
	set -- examples/0"$$N"-*; \
	if [[ $$# != 1 || ! -d "$$1" ]]; then echo "Expected one directory for example $$N" >&2; exit 1; fi; \
	echo "### $$1"; "$$1/apply.sh" && "$$1/test.sh"

test-all: ## Apply and test every example in order
	@set -e; for n in 1 2 3 4 5 6 7; do $(MAKE) --no-print-directory example N=$$n; done
