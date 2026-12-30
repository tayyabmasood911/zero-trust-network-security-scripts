SHELL := /usr/bin/env bash

.PHONY: help validate lint test clean

help:
	@echo "Available commands:"
	@echo "  make validate  - Run bash syntax checks and optional shellcheck"
	@echo "  make lint      - Run Python and shell syntax checks"
	@echo "  make test      - Execute automated test suite"
	@echo "  make clean     - Clean temporary Python cache files"

validate:
	bash -n file-integrity.sh security-audit.sh firewall/apply-firewall.sh mtls/generate_mtls_certs.sh spire/register-workload.sh scripts/healthcheck.sh
	@if command -v shellcheck >/dev/null 2>&1; then shellcheck file-integrity.sh security-audit.sh firewall/apply-firewall.sh mtls/generate_mtls_certs.sh spire/register-workload.sh scripts/healthcheck.sh; else echo "[INFO] shellcheck not installed; skipped static lint."; fi

lint:
	python3 -m py_compile mtls/mtls_cert_manager.py tests/test_validation.py
	bash -n file-integrity.sh security-audit.sh firewall/apply-firewall.sh mtls/generate_mtls_certs.sh spire/register-workload.sh scripts/healthcheck.sh

test:
	python3 -m pytest -v

clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -exec rm -rf {} +
