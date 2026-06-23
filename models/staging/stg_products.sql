with source as (

    select * from {{ source('raw', 'raw_products') }}

),

cleaned as (

    select
        product_id,
        trim(product_name)              as product_name,
        category,
        cast(price as decimal)          as price,
        cast(stock_qty as integer)      as stock_qty,

        case
            when price < 50  then 'Budget'
            when price < 200 then 'Mid-Range'
            else 'Premium'
        end as price_tier

    from source

)

select * from cleaned
