with int_bitcoin_cash__address_movements_prep as (
    select
        address_sk_id
        , address_nk_id
        , block_created_at
        , is_coinbase
        , movement_amount_satoshis
    from {{ ref('int_bitcoin_cash__address_movements_prep') }}
)

, aggregated_address_movements as (
    select
        address_sk_id
        , address_nk_id
        , max(block_created_at) as last_activity_at
        , logical_or(is_coinbase) as has_coinbase_activity
        , sum(movement_amount_satoshis) as net_movement_amount_satoshis
    from int_bitcoin_cash__address_movements_prep
    group by all
)

, filtered_addresses as (
    select
        address_sk_id
        , address_nk_id
        , net_movement_amount_satoshis
        , date(max(last_activity_at) over ()) as as_of_date
    from aggregated_address_movements
    qualify not has_coinbase_activity
)

-- Force PR failure for testing purposes
select * from filtered_addresse
