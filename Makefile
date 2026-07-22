# ─────────────────────────────────────────────────────────────────────────────
# Learning Canvas — Makefile
# Requires: make (choco install make), Java 21, Node.js, PostgreSQL
# ─────────────────────────────────────────────────────────────────────────────

SHELL := powershell.exe
.SHELLFLAGS := -NoProfile -Command

PSQL := "C:\Program Files\PostgreSQL\17\bin\psql.exe"

.PHONY: help install run build test clean css css-watch db-create db-drop db-refresh db-seed db-table migrate migrate-info lint

help: ## Show available commands
	@findstr /R "^[a-zA-Z_-]*:.*##" Makefile

# ─── Dependencies ─────────────────────────────────────────────────────────────

install: ## Install npm dependencies (Tailwind)
	npm install

# ─── CSS (Tailwind) ───────────────────────────────────────────────────────────

css: ## Build Tailwind CSS (production)
	npx tailwindcss -i ./src/main/resources/static/css/input.css -o ./src/main/resources/static/css/output.css --minify

css-watch: ## Watch & rebuild Tailwind CSS on changes
	npx tailwindcss -i ./src/main/resources/static/css/input.css -o ./src/main/resources/static/css/output.css --watch

# ─── Application ──────────────────────────────────────────────────────────────

run: css ## Build CSS then start Spring Boot app
	.\gradlew.bat bootRun

dev: ## Start Spring Boot with continuous build (DevTools auto-restart)
	.\gradlew.bat bootRun --args='--spring.profiles.active=default'

build: css ## Build the JAR
	.\gradlew.bat build

test: ## Run tests
	.\gradlew.bat test

clean: ## Clean build artifacts
	.\gradlew.bat clean

# ─── Database ─────────────────────────────────────────────────────────────────

db-create: ## Create the PostgreSQL database
	& $(PSQL) -U postgres -c "CREATE DATABASE learning_canvas;"

db-drop: ## Drop the PostgreSQL database (terminates active connections first)
	& $(PSQL) -U postgres -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname='learning_canvas' AND pid <> pg_backend_pid();" ; & $(PSQL) -U postgres -c "DROP DATABASE IF EXISTS learning_canvas;"

db-refresh: db-drop db-create ## Drop, recreate DB, and re-migrate (fresh start)
	@echo "Database refreshed. Run 'make run' to apply migrations."

db-seed: ## Seed database with sample data
	& $(PSQL) -U postgres -d learning_canvas -f ./src/main/resources/db/seed.sql

db-table: ## Create a new migration file (usage: make db-table NAME=create_courses)
	powershell -Command "$$ts = Get-Date -Format 'yyyyMMddHHmmss'; New-Item -Force -Path ./src/main/resources/db/migration/V$${ts}__$(NAME).sql -ItemType File"

migrate: ## Run Flyway migrations via Gradle bootRun (auto on startup)
	.\gradlew.bat bootRun

migrate-info: ## Show Flyway migration status
	.\gradlew.bat flywayInfo

# ─── Utility ──────────────────────────────────────────────────────────────────

lint: ## Check Kotlin code style
	.\gradlew.bat check
