/*
  product_performance.sql
  -----------------------
  Product-level sales and delivery performance metrics.
  Useful for inventory planning, revenue contribution, and dark-store optimisation.
*/

with products as (
    select * from {{ ref('stg_products') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
    where is_delivered = true
),

product_metrics as (

    select
        product_id,
        count(order_id)                     as total_orders,
        sum(quantity)                       as total_units_sold,
        sum(total_amount)                   as total_revenue,
        round(avg(total_amount), 2)         as avg_order_value,
        round(avg(delivery_time_mins), 1)   as avg_delivery_time_mins,
        sum(case when is_sla_breach then 1 else 0 end) as sla_breaches,
        round(100.0 * sum(case when is_sla_breach then 1 else 0 end)
              / count(order_id), 1)         as sla_breach_rate_pct,
        count(distinct city)                as cities_served

    from orders
    group by product_id

),

final as (

    select
        p.product_id,
        p.product_name,
        p.category,
        p.price,
        p.price_tier,
        p.stock_qty,

        coalesce(m.total_orders, 0)           as total_orders,
        coalesce(m.total_units_sold, 0)       as total_units_sold,
        coalesce(m.total_revenue, 0)          as total_revenue,
        coalesce(m.avg_order_value, 0)        as avg_order_value,
        coalesce(m.avg_delivery_time_mins, 0) as avg_delivery_time_mins,
        coalesce(m.sla_breaches, 0)           as sla_breaches,
        coalesce(m.sla_breach_rate_pct, 0)    as sla_breach_rate_pct,
        coalesce(m.cities_served, 0)          as cities_served,

        -- Demand ranking within category
        rank() over (
            partition by p.category
            order by coalesce(m.total_units_sold, 0) desc
        ) as rank_in_category

    from products p
    left join product_metrics m using (product_id)

)

select * from final
order by total_revenue desc
