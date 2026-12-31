SHELL := /usr/bin/env bash
.PHONY: help check test test-static test-all build docs-sync docs-build docs-serve
.DEFAULT_GOAL := help

DOCS_VENV := $(HOME)/.local/venvs/docker-cfwarp-docs
DOCS_CACHE := /tmp/.uv-cache-docker-cfwarp-docs
DOCS_UV := UV_PROJECT_ENVIRONMENT=$(DOCS_VENV) UV_CACHE_DIR=$(DOCS_CACHE) UV_LINK_MODE=copy uv

help:
	@echo "Checks & Tests:"
	@echo "  make check        - Run static/unit tests + Zensical docs build"
	@echo "  make test-static  - Run offline static & regression tests (./tests/run.sh static)"
	@echo "  make test         - Run static + Docker build verification (./tests/run.sh)"
	@echo "  make test-all     - Run full suite including live WARP container tests"
	@echo "  make build        - Build local docker-cfwarp image"
	@echo ""
	@echo "Documentation:"
	@echo "  make docs-sync    - Sync Zensical documentation dependencies"
	@echo "  make docs-build   - Build Zensical documentation site (--clean --strict)"
	@echo "  make docs-serve   - Serve Zensical documentation locally"

check: test-static docs-build

test-static:
	./tests/run.sh static

test:
	./tests/run.sh

test-all:
	./tests/run.sh all

build:
	docker build -t docker-cfwarp .

docs-sync:
	cd docs && $(DOCS_UV) sync --locked

docs-build:
	cd docs && $(DOCS_UV) sync --locked && $(DOCS_UV) run zensical build --clean --strict

docs-serve:
	cd docs && $(DOCS_UV) run zensical serve
