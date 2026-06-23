/*
  customer_metrics.sql
  --------------------
  Customer-level aggregated metrics: total orders, revenue, LTV tier,
  average order value, and delivery performance.
  Mirrors the kind of customer analytics work done at Dunzo.
*/

with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

order_metrics as (

    select
        customer_id,
        count(order_id)                                         as total_orders,
        sum(case when is_delivered then 1 else 0 end)          as delivered_orders,
        sum(case when is_cancelled then 1 else 0 end)          as cancelled_orders,
        sum(case when is_delivered then total_amount else 0 end) as total_revenue,
        round(avg(case when is_delivered then total_amount end), 2) as avg_order_value,
        min(order_date)                                         as first_order_date,
        max(order_date)                                         as last_order_date,
        round(avg(delivery_time_mins), 1)                      as avg_delivery_time_mins,
        sum(case when is_sla_breach then 1 else 0 end)         as total_sla_breaches,
        count(distinct order_month)                             as active_months

    from orders
    group by customer_id

),

final as (

    select
        c.customer_id,
        c.full_name,
        c.city,
        c.segment,
        c.registration_date,

        coalesce(m.total_orders, 0)           as total_orders,
        coalesce(m.delivered_orders, 0)       as delivered_orders,
        coalesce(m.cancelled_orders, 0)       as cancelled_orders,
        coalesce(m.total_revenue, 0)          as total_revenue,
        coalesce(m.avg_order_value, 0)        as avg_order_value,
        m.first_order_date,
        m.last_order_date,
        coalesce(m.avg_delivery_time_mins, 0) as avg_delivery_time_mins,
        coalesce(m.total_sla_breaches, 0)     as total_sla_breaches,
        coalesce(m.active_months, 0)          as active_months,

        -- LTV Tier based on total revenue
        case
            when coalesce(m.total_revenue, 0) >= 5000 then 'High Value'
            when coalesce(m.total_revenue, 0) >= 2000 then 'Mid Value'
            else 'Low Value'
        end as ltv_tier,

        -- Cancellation rate
        case
            when coalesce(m.total_orders, 0) = 0 then 0
            else round(100.0 * coalesce(m.cancelled_orders, 0) / m.total_orders, 1)
        end as cancellation_rate_pct

    from customers c
    left join order_metrics m using (customer_id)

)

select * from final
order by total_revenue desc
