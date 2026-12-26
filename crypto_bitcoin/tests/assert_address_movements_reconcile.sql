with stg_bitcoin_cash__transactions as (
    select
        is_coinbase
        , input_list
        , output_list
    from {{ ref('stg_bitcoin_cash__transactions') }}
)

, fct_address_net_movements as (
    select
        address_nk_id
        , net_movement_amount_satoshis
    from {{ ref('fct_address_net_movements') }}
)

, calculated_totals as (
    select
        spent_input.addresses[safe_offset(0)] as address_nk_id
        , 0 as received_satoshis
        , sum(spent_input.value) as spent_satoshis
        , countif(transactions.is_coinbase) as coinbase_count
    from stg_bitcoin_cash__transactions as transactions
    cross join unnest(transactions.input_list) as spent_input
    group by all

    union all

    select
        created_output.addresses[safe_offset(0)] as address_nk_id
        , sum(created_output.value) as received_satoshis
        , 0 as spent_satoshis
        , countif(transactions.is_coinbase) as coinbase_count
    from stg_bitcoin_cash__transactions as transactions
    cross join unnest(transactions.output_list) as created_output
    group by all
)

, expected_movements as (
    select
        address_nk_id
        , sum(received_satoshis) - sum(spent_satoshis) as expected_satoshis
    from calculated_totals
    group by all
    having sum(coinbase_count) = 0
)

select
    fct_address_net_movements.net_movement_amount_satoshis
    , expected_movements.expected_satoshis
    , coalesce(fct_address_net_movements.address_nk_id, expected_movements.address_nk_id) as address_nk_id
from fct_address_net_movements
full outer join expected_movements
    on fct_address_net_movements.address_nk_id = expected_movements.address_nk_id
where fct_address_net_movements.net_movement_amount_satoshis is distinct from expected_movements.expected_satoshis
