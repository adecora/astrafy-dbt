# THC: Data transformation with dbt-core / CI with GitHub Actions

- [x] Materialize a staging table from the raw table `transactions` (dataset ID: `bigquery-public-data.crypto_bitcoin_cash`) that only selects the last three months of data from this raw table.
- [x] Materialize a data mart table that gives the current balance for all addresses and excludes addresses that has at least one transaction on Coinbase.
- [x] Run dbt Core when a pull request opens or receives new commits.

## Setup

Install [uv](https://docs.astral.sh/uv/), Make, and the [Google Cloud CLI](https://cloud.google.com/sdk/docs/install).
Check the project and service account in [profiles.yml](crypto_bitcoin/profiles.yml), then run from the repository root:

```bash
uv sync --locked
uv run pre-commit install
gcloud auth application-default login
uv run --locked dbt deps --project-dir crypto_bitcoin --profiles-dir crypto_bitcoin
make dbt-debug
```

| Command | Purpose |
| --- | --- |
| `make lint` | Run pre-commit checks on tracked files |
| `make dbt-lint` | Lint SQL with SQLFluff |
| `make dbt-run` | Run the models in BigQuery |
| `make dbt-test` | Run dbt tests |
| `make dbt-docs` | Generate and serve [local docs](http://127.0.0.1:8080) |

## Bitcoin Cash staging and datamart

See the [dbt project guide](crypto_bitcoin/README.md) for the development build, tests, date boundaries, and transaction field definitions.

`datamart.fct_address_net_movements` reports signed three-month changes for addresses without blockchain coinbase activity in that window. A current balance requires opening balances. Coinbase exchange attribution requires an additional data source.

## GitHub Actions

- [Validate dbt](.github/workflows/dbt-pr.yml) runs `dbt run --target ci` when a PR opens or receives new commits. Set `DBT_CI_PROJECT` (variable) and `GCP_SA_KEY` (service account JSON secret) in the `dbt-ci` environment. Require the `dbt-build` check on `main` to block merges on failure.
- [Publish dbt docs](.github/workflows/dbt-docs.yml) deploys to GitHub Pages on pushes to `main` or manual runs. Set **Settings → Pages → Source** to **GitHub Actions**.

## Agent Skills

The project includes agent skills under `.agents/skills/`:

- `dbt-best-practices` ([Skill guide](.agents/skills/dbt-best-practices/SKILL.md)) — dbt model layers, naming conventions, SQL style, documentation, testing, and BigQuery performance.

The skill is bundled with the project. No separate installation is required.

## Demo

Watch the [dbt demo](https://drive.google.com/file/d/1OHjo0OAWt0vJOVbPMmMM3L1cKd3xVlcj/view?usp=drive_link).

## References

- [dbt and BigQuery](https://docs.getdbt.com/guides/bigquery?step=1&version=2)

## License

MIT
