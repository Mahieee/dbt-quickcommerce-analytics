/*
  orders_summary.sql
  ------------------
  Order-level fact table joining orders, customers, products, and riders.
  Powers executive dashboards and operational reporting.
*/

with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

riders as (
    select * from {{ ref('stg_riders') }}
),

final as (

    select
        -- Order identifiers
        o.order_id,
        o.order_date,
        o.order_month,
        o.order_time_slot,
        o.city,

        -- Customer details
        c.customer_id,
        c.full_name       as customer_name,
        c.segment         as customer_segment,

        -- Product details
        p.product_id,
        p.product_name,
        p.category        as product_category,
        p.price_tier,

        -- Rider details
        r.rider_id,
        r.rider_name,
        r.performance_tier as rider_tier,

        -- Order metrics
        o.status,
        o.quantity,
        o.unit_price,
        o.total_amount,
        o.delivery_time_mins,
        o.is_delivered,
        o.is_cancelled,
        o.is_sla_breach

    from orders o
    left join customers c using (customer_id)
    left join products  p using (product_id)
    left join riders    r using (rider_id)

)

select * from final
