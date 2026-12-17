.DEFAULT_GOAL := check
SHELL := /bin/bash
.SHELLFLAGS := -euo pipefail -c

.PHONY: install up down check lint types test sast audit licences eval

install: ## Install the locked dependencies
	uv sync --locked

up: ## Build and start the stack, and wait until it is healthy
	docker compose up --build --detach --wait

down: ## Stop the stack and keep its data
	docker compose down

check: lint types test sast audit licences ## Everything CI runs, except gitleaks and the SBOM

lint:
	uv run --locked ruff check src tests
	uv run --locked ruff format --check src tests

types:
	uv run --locked mypy

test:
	uv run --locked pytest

sast: ## Semgrep downloads its rules; no code or metrics are sent
	uv run --locked bandit --quiet --recursive src
	uv run --locked semgrep scan --error --quiet --metrics=off --disable-version-check \
		--config p/python --config p/security-audit --config p/dockerfile --config p/github-actions

audit:
	uv export --locked --no-emit-project --quiet \
		| uv run --locked pip-audit --disable-pip --require-hashes --requirement /dev/stdin

licences:
	uv run --locked pip-licenses > /dev/null

eval:
	@echo "make eval needs the labelled set eval/v1, which arrives in M4." >&2; exit 1
