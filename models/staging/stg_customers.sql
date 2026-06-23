with source as (

    select * from {{ source('raw', 'raw_customers') }}

),

cleaned as (

    select
        customer_id,
        first_name || ' ' || last_name  as full_name,
        first_name,
        last_name,
        city,
        segment,
        cast(registration_date as date) as registration_date,
        lower(email)                    as email

    from source

)

select * from cleaned
