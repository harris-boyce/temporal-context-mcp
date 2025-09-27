# Makefile (Development shortcuts)
.PHONY: help dev test lint clean deploy

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

dev: ## Start development server
	python scripts/dev.py server

test: ## Run tests
	python scripts/dev.py test

test-watch: ## Run tests in watch mode
	python scripts/dev.py test-watch

lint: ## Run linting and formatting
	python scripts/dev.py lint

clean: ## Clean up generated files
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -delete
	rm -rf .pytest_cache
	rm -rf .coverage
	rm -rf htmlcov
	rm -rf .mypy_cache

deploy: ## Deploy to Railway
	python scripts/deploy.py

install: ## Install dependencies
	pip install -r requirements.txt

install-dev: ## Install development dependencies  
	pip install -r requirements.txt -r requirements-dev.txt

check: ## Run all checks (lint + test)
	make lint
	make test

docker-build: ## Build Docker image
	docker build -t temporal-mcp-server .

docker-run: ## Run Docker container
	docker run -p 8000:8000 --env-file .env temporal-mcp-server
