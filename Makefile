.DEFAULT_GOAL := help

SHELL := bash

# BASE_DIR := $(shell cd "`dirname "$0"`" >/dev/null 2>&1 && pwd)

##@ Lint && Format

.PHONY: fmt
fmt: fmt-markdown fmt-toml fmt-yaml fmt-shell fmt-python ## Format all files

.PHONY: fmt-markdown
fmt-markdown: ## Format markdown files
	rumdl check --fix
	rumdl fmt

.PHONY: fmt-toml
fmt-toml: ## Format toml files
	taplo fmt

.PHONY: fmt-yaml
fmt-yaml: ## Format yaml files
	ryl format .

.PHONY: fmt-shell
fmt-shell: ## Format shell scripts
	shfmt -ln=auto -i 4 -ci -bn -w .

.PHONY: fmt-python
fmt-python: ## Format Python files
	uv run ruff check --fix
	uv run ty check --fix
	uv run isort .
	uv run ruff format

.PHONY: autocorrect
autocorrect: ## Fix CJK spelling errors in markdown files
	autocorrect --fix **/*.md

##@ General

.PHONY: help
help: ## Print help messages
	@./.make/help "$(MAKEFILE_LIST)"
