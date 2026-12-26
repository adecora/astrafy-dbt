with stg_bitcoin_cash__transactions as (
    select
        record_source
        , transaction_id
        , block_created_at
        , is_coinbase
        , input_list
        , output_list
    from {{ ref('stg_bitcoin_cash__transactions') }}
)

, combined_movements as (
    select
        transactions.record_source
        , transactions.block_created_at
        , transactions.is_coinbase
        , transaction_input.addresses
        , concat(transactions.transaction_id, ':input:', cast(transaction_input.index as string)) as movement_nk_id
        , -transaction_input.value as movement_amount_satoshis
    from stg_bitcoin_cash__transactions as transactions
    cross join unnest(transactions.input_list) as transaction_input

    union all

    select
        transactions.record_source
        , transactions.block_created_at
        , transactions.is_coinbase
        , transaction_output.addresses
        , concat(transactions.transaction_id, ':output:', cast(transaction_output.index as string)) as movement_nk_id
        , transaction_output.value as movement_amount_satoshis
    from stg_bitcoin_cash__transactions as transactions
    cross join unnest(transactions.output_list) as transaction_output
)

, identified_addresses as (
    select
        record_source
        , movement_nk_id
        , block_created_at
        , is_coinbase
        , movement_amount_satoshis
        , case
            when array_length(addresses) = 1 then nullif(trim(addresses[safe_offset(0)]), '')
        end as address_nk_id
    from combined_movements
)

, keyed_movements as (
    select
        record_source
        , movement_nk_id
        , address_nk_id
        , block_created_at
        , is_coinbase
        , movement_amount_satoshis
        , {{ null_safe_surrogate_key('movement_nk_id') }} as movement_sk_id
        , {{ null_safe_surrogate_key('address_nk_id') }} as address_sk_id
    from identified_addresses
)

select * from keyed_movements
