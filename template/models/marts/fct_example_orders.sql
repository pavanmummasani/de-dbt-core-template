with

orders as (

    select * from {{ ref('stg_example__orders') }}

),

final as (

    select
        order_id,
        customer_id,
        order_total,
        ordered_at,
        cast(ordered_at as date) as order_date

    from orders

)

select * from final
