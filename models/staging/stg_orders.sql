with source as (

    select * from {{ source('raw', 'raw_orders') }}

),

cleaned as (

    select
        order_id,
        customer_id,
        product_id,
        rider_id,
        cast(order_date as date)    as order_date,
        order_hour,
        lower(trim(status))         as status,
        quantity,
        cast(unit_price as decimal) as unit_price,
        cast(total_amount as decimal) as total_amount,
        cast(delivery_time_mins as integer) as delivery_time_mins,
        city,

        -- Derived fields
        date_trunc('month', cast(order_date as date)) as order_month,

        case
            when lower(status) = 'delivered' then true
            else false
        end as is_delivered,

        case
            when lower(status) = 'cancelled' then true
            else false
        end as is_cancelled,

        case
            when delivery_time_mins is not null
             and delivery_time_mins > 45 then true
            else false
        end as is_sla_breach,

        case
            when order_hour between 7  and 11 then 'Morning'
            when order_hour between 12 and 16 then 'Afternoon'
            when order_hour between 17 and 20 then 'Evening'
            else 'Night'
        end as order_time_slot

    from source

)

select * from cleaned
