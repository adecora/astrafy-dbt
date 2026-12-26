# Bitcoin Cash staging and datamart

Run from this directory with a `crypto_bitcoin` profile configured for a BigQuery development dataset in the US. The account needs read access to the public source and its partition metadata, plus permission to run jobs and create tables in the `staging` and `datamart` datasets.

```bash
uv run --locked dbt deps
uv run --locked dbt build --target dev --select stg_bitcoin_cash__transactions+
```

## Transaction window

[`stg_bitcoin_cash__transactions`](models/staging/bitcoin_cash/stg_bitcoin_cash__transactions.sql) materializes one row per transaction from `bigquery-public-data.crypto_bitcoin_cash.transactions`. The table covers the latest populated source month and the preceding two calendar months. For example, a latest partition of `20240501` selects March through May 2024, including any partial data for May. Missing months do not extend the window.

The [partition macro](macros/get_latest_partition_date.sql) reads BigQuery metadata during compilation and fails if there are no populated date partitions. The SQLFluff macro in `../.sqlfluff` supplies a date only for offline linting.

## Reading the staged data

- `transaction_id` is the original transaction hash. `input_list` and `output_list` preserve the source order and omit `script_asm` and `script_hex` to fit the BigQuery sandbox storage limit. An amount shared by several addresses should not be counted in full for each address.
- Amounts are in satoshis (100,000,000 per BCH). Coinbase transactions have no spent inputs, so their input value can be null.
- `is_coinbase` identifies a miner reward. Identifying the Coinbase exchange requires separate address attribution.
- A three-month window supports net movement calculations. Current balances also require opening balances or earlier transaction history.

## Address movements

The development profile creates two tables:

| Relation | Materialization | Grain |
| --- | --- | --- |
| `staging.stg_bitcoin_cash__transactions` | Table | Transaction |
| `datamart.fct_address_net_movements` | Table | Eligible active address |

dbt inlines the ephemeral movement model into the fact query as a CTE.
It calls [`generate_schema_name`](macros/generate_schema_name.sql) automatically to place the fact table in `datamart` instead of `staging_datamart`.

To reuse the existing staging table, run:

```bash
uv run --locked dbt build --target dev --select int_bitcoin_cash__address_movements_prep+
```

An input debits its address and an output credits its address. Each must identify exactly one nonblank address. The movement model returns a null key for ambiguous attribution so the upstream tests block publication during a build.

The fact table excludes an address entirely if it appears in a coinbase transaction in the staged period, even if it also has ordinary activity.
`net_movement_amount_satoshis` includes zero and negative changes.
`as_of_date` is the latest observed UTC block date before exclusions.
The reconciliation test independently totals staged inputs and outputs and checks for missing or unexpected addresses and incorrect amounts.
