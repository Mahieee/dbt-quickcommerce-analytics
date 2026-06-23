with source as (

    select * from {{ source('raw', 'raw_riders') }}

),

cleaned as (

    select
        rider_id,
        rider_name,
        city,
        cast(rating as decimal) as rating,
        cast(is_active as boolean) as is_active,

        case
            when rating >= 4.5 then 'Top Performer'
            when rating >= 4.0 then 'Good'
            when rating >= 3.5 then 'Average'
            else 'Needs Improvement'
        end as performance_tier

    from source

)

select * from cleaned
