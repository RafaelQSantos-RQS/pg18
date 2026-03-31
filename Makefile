# Makefile for PostgreSQL Swarm management

.DEFAULT_GOAL := help

ifneq (,$(wildcard ./.env))
	include ./.env
	export
endif

ENV_FILE         = values/.env
ENV_TEMPLATE     = .env.template
DOCKER_NETWORK   = swarm-net
SECRET_NAME      = POSTGRES_18_PASSWORD
STACK_NAME       = pg18

define log
	@echo "[$$(date '+%Y-%m-%d %H:%M:%S')] $(1)"
endef

.PHONY: help setup deploy remove status logs pull validate volume

help: ## Show this help message
	@echo ""
	@echo "  ╔══════════════════════════════════════════════════════════════════╗"
	@echo "  ║                POSTGRESQL SWARM MANAGEMENT                       ║"
	@echo "  ╚══════════════════════════════════════════════════════════════════╝"
	@echo ""
	@echo "  📋  SETUP"
	@echo "  ────────────────────────────────────────────────────────────────────"
	@echo "    make setup              Generate values/.env and values/secrets from templates"
	@echo "    make volume             Create Docker volume POSTGRES_18_PGDATA"
	@echo "    make secrets            Create Docker secrets from values/secrets"
	@echo ""
	@echo "  🚀  DEPLOY"
	@echo "  ────────────────────────────────────────────────────────────────────"
	@echo "    make deploy             Deploy PostgreSQL stack to Swarm"
	@echo "    make remove             Remove PostgreSQL stack from Swarm"
	@echo "    make status             Show stack status"
	@echo "    make logs               Show PostgreSQL logs"
	@echo "    make pull               Pull latest images"
	@echo "    make validate           Validate network, volume, and secrets"
	@echo ""
	@echo "  Prerequisites:"
	@echo "    - Run 'make setup' and edit values/.env and values/secrets/*"
	@echo "    - Run 'make secrets' to create Docker secrets"
	@echo "    - Ensure $(DOCKER_NETWORK) network and POSTGRES_18_PGDATA volume exist"
	@echo ""

setup: ## Generate .env and values from templates
	@sh scripts/setup.sh

volume: ## Create Docker volume if not exists
	@sh scripts/volume.sh

secrets: ## Create Docker secrets from values
	@sh scripts/secrets.sh

deploy: ## Deploy PostgreSQL to Swarm
	$(call log,Deploying PostgreSQL to Swarm...)
	@if [ -f $(ENV_FILE) ]; then \
		export $$(cat $(ENV_FILE) | xargs) && docker stack deploy --with-registry-auth --detach=true -c compose/docker-stack.yml $(STACK_NAME); \
	else \
		$(call log,❌ $(ENV_FILE) not found. Run 'make setup' first.); \
		exit 1; \
	fi
	$(call log,PostgreSQL deployed to Swarm)

remove: ## Remove PostgreSQL from Swarm
	$(call log,Removing PostgreSQL from Swarm...)
	@docker stack rm $(STACK_NAME)
	$(call log,PostgreSQL removed from Swarm)

status: ## Show stack status
	@docker stack ps $(STACK_NAME)

logs: ## Show PostgreSQL logs
	@docker service logs $(STACK_NAME)_db -f

pull: ## Pull latest images
	$(call log,Pulling latest images...)
	@docker pull postgres:18
	$(call log,Images pulled)

validate: ## Validate existence of .env, network, secrets, and volume
	@sh scripts/validate.sh
