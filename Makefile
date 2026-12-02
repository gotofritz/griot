# Developer tasks. Run `make` or `make help` to list them.
#
# A target shows up in `make help` when its rule line ends in `## description`.
# Variables can be set on the command line, e.g. `make test ARGS="redact"`.

.DEFAULT_GOAL := help
SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c

ARGS ?=

.PHONY: help audit build fmt fmt-check lint lint-fix qa test test-hooks

help: ## List the available targets
	@echo "Usage: make <target> [VAR=value]"
	@echo
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

audit: ## Check locked dependencies for known vulnerabilities (needs cargo-audit)
	cargo audit

build: ## Build every crate
	cargo build --workspace

fmt: ## Format the code
	cargo fmt --all

fmt-check: ## Fail if the code is not formatted
	cargo fmt --all -- --check

lint: ## Run clippy, warnings are errors
	cargo clippy --workspace --all-targets -- -D warnings

lint-fix: ## Apply clippy's automatic fixes
	cargo clippy --workspace --all-targets --fix --allow-dirty --allow-staged -- -D warnings

# ARGS is a test-name filter, e.g. `make test ARGS="redact"`: no coverage, the fast loop.
test: ## Run the tests; ARGS filters by test name
	cargo test --workspace $(ARGS)

test-hooks: ## Run the regression tests for the Claude Code hooks in .claude/hooks (part of qa)
	bash .claude/hooks/test-caveman-patterns.sh
	bash .claude/hooks/test-ponytail.sh
	bash .claude/hooks/test-check-tdd.sh
	bash .claude/hooks/test-check-branch-name.sh

qa: fmt-check lint test test-hooks ## Everything that must pass before a PR
