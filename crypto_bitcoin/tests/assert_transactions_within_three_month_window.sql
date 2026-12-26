{% set latest_date = get_latest_partition_date(source('bitcoin_cash', 'transactions')) %}

with stg_bitcoin_cash__transactions as (
    select
        block_month_date
        , block_created_at
    from {{ ref('stg_bitcoin_cash__transactions') }}
)

, checked_months as (
    select
        count(*) as transaction_count
        , max(block_month_date) as last_month_date
        , min(block_month_date) as first_month_date
        , countif(block_month_date != date_trunc(date(block_created_at), month)) as mismatch_count
    from stg_bitcoin_cash__transactions
)

select *
from checked_months
where
    transaction_count = 0
    or mismatch_count > 0
    or last_month_date != date_trunc(date '{{ latest_date }}', month)
    or first_month_date < date_sub(date_trunc(date '{{ latest_date }}', month), interval 2 month)
