PROJECT_DIR ?= crypto_bitcoin/
DBT_CMD ?= DBT_PROJECT_DIR=$(PROJECT_DIR) DBT_PROFILES_DIR=$(PROJECT_DIR) uv run --locked dbt
DBT_TARGET ?= dev

.PHONY: lint
lint:
	uv run pre-commit run --all-files

.PHONY: dbt-debug
dbt-debug:
	$(DBT_CMD) debug --target $(DBT_TARGET)

.PHONY: dbt-run
dbt-run:
	$(DBT_CMD) run --target $(DBT_TARGET)

.PHONY: dbt-lint
dbt-lint:
	uv run --locked sqlfluff lint $(PROJECT_DIR)

.PHONY: dbt-test
dbt-test:
	$(DBT_CMD) test --target $(DBT_TARGET)

.PHONY: dbt-docs
dbt-docs:
	$(DBT_CMD) docs generate --target $(DBT_TARGET)
	$(DBT_CMD) docs serve --target $(DBT_TARGET) --host 127.0.0.1
