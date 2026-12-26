{% set transactions = source('bitcoin_cash', 'transactions') %}
{% set latest_date = get_latest_partition_date(transactions) %}

with transactions as (
    select
        `hash`
        , block_hash
        , block_timestamp_month
        , block_timestamp
        , is_coinbase
        , block_number
        , `size`
        , virtual_size
        , version
        , lock_time
        , input_count
        , output_count
        , input_value
        , output_value
        , fee
        , array(
            select as struct
                transaction_input.index
                , transaction_input.spent_transaction_hash
                , transaction_input.spent_output_index
                , transaction_input.sequence
                , transaction_input.required_signatures
                , transaction_input.type
                , transaction_input.addresses
                , transaction_input.value
            from unnest(inputs) as transaction_input with offset as input_position
            order by input_position
        ) as inputs
        , array(
            select as struct
                transaction_output.index
                , transaction_output.required_signatures
                , transaction_output.type
                , transaction_output.addresses
                , transaction_output.value
            from unnest(outputs) as transaction_output with offset as output_position
            order by output_position
        ) as outputs
    from {{ transactions }}
    where
        block_timestamp_month between date_sub(date_trunc(date '{{ latest_date }}', month), interval 2 month)
        and date '{{ latest_date }}'
)

, standardized_transactions as (
    select
        'bitcoin_cash' as record_source
        , cast(`hash` as string) as transaction_id
        , cast(block_hash as string) as block_id
        , cast(block_timestamp_month as date) as block_month_date
        , cast(block_timestamp as timestamp) as block_created_at
        , cast(is_coinbase as bool) as is_coinbase
        , inputs as input_list
        , outputs as output_list
        , cast(block_number as int64) as block_number
        , cast(`size` as int64) as transaction_size_bytes
        , cast(virtual_size as int64) as transaction_virtual_size_bytes
        , cast(version as int64) as transaction_version
        , cast(lock_time as int64) as lock_time
        , cast(input_count as int64) as input_count
        , cast(output_count as int64) as output_count
        , cast(input_value as numeric) as input_amount_satoshis
        , cast(output_value as numeric) as output_amount_satoshis
        , cast(fee as numeric) as fee_amount_satoshis
    from transactions
)

select * from standardized_transactions
