# Developer tasks. Run `make` or `make help` to list them.

SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c

include mk/common.mk

# Extra cargo test arguments, e.g. make test ARGS="redact"
ARGS ?=

.PHONY: setup install audit build fmt lint lint-fix qa test

setup: ## Prepare a clone: download the locked dependencies
	cargo fetch --locked

install: ## Install the griot command from this clone
	cargo install --locked --path crates/griot-cli

audit: ## Check the locked dependencies for known vulnerabilities (needs cargo-audit)
	cargo audit

build: ## Build every crate
	cargo build --workspace

fmt: ## Format the code
	cargo fmt --all

lint: ## Check the formatting and run clippy, warnings are errors; changes no file
	cargo fmt --all -- --check
	cargo clippy --workspace --all-targets -- -D warnings

lint-fix: ## Apply clippy's automatic fixes, then format
	cargo clippy --workspace --all-targets --fix --allow-dirty --allow-staged -- -D warnings
	cargo fmt --all

test: ## Run the tests (narrow with ARGS="<name filter>")
	cargo test --workspace $(ARGS)

qa: lint test test-hooks ## Everything that must pass before a PR; changes no file
