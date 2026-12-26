# THC: Data transformation with dbt-core / CI with GitHub Actions

- [x] Materialize a staging table from the raw table `transactions` (dataset ID: `bigquery-public-data.crypto_bitcoin_cash`) that only selects the last three months of data from this raw table.
- [ ] Materialize a data mart table that gives the current balance for all addresses and excludes addresses that has at least one transaction on Coinbase.
- [x] Run dbt Core when a pull request opens, reopens, or receives new commits.

## Setup

Install the project and development dependencies with [uv](https://docs.astral.sh/uv/):

```bash
uv sync --locked
```

Install the Git hook once per clone, then check all tracked files:

```bash
uv run pre-commit install
uv run pre-commit run --all-files
```

## Bitcoin Cash staging and datamart

See the [dbt project guide](crypto_bitcoin/README.md) for the development build, tests, date boundaries, and transaction field definitions.

`datamart.fct_address_net_movements` reports signed three-month changes for addresses without blockchain coinbase activity in that window. A current balance requires opening balances. Coinbase exchange attribution requires an additional data source.


## Agent Skills

The project includes agent skills under `.agents/skills/`:

- `dbt-best-practices` ([Skill guide](.agents/skills/dbt-best-practices/SKILL.md)) — dbt model layers, naming conventions, SQL style, documentation, testing, and BigQuery performance.

The skill is bundled with the project. No separate installation is required.

## References

- [dbt and BigQuery](https://docs.getdbt.com/guides/bigquery?step=1&version=2)

## License

MIT
