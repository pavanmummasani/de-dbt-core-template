with

source as (

    select * from {{ source('example', 'orders') }}

),

renamed as (

    select
        id as order_id,
        customer_id,
        cast(order_total as number(12, 2)) as order_total,
        cast(ordered_at as timestamp_ntz) as ordered_at

    from source

)

select * from renamed
