/*
  executive_kpis.sql
  ------------------
  Top-level business KPIs for executive dashboards.
  Run with: dbt compile --select analyses/executive_kpis
*/

with orders as (
    select * from {{ ref('orders_summary') }}
),

kpis as (

    select
        -- Revenue KPIs
        sum(total_amount)                                             as total_gmv,
        sum(case when is_delivered then total_amount else 0 end)     as delivered_gmv,
        round(avg(case when is_delivered then total_amount end), 2)  as avg_order_value,

        -- Volume KPIs
        count(order_id)                                               as total_orders,
        sum(case when is_delivered then 1 else 0 end)                as delivered_orders,
        sum(case when is_cancelled then 1 else 0 end)                as cancelled_orders,

        -- Delivery KPIs
        round(avg(case when is_delivered then delivery_time_mins end), 1) as avg_delivery_time_mins,
        sum(case when is_sla_breach then 1 else 0 end)               as total_sla_breaches,
        round(
            100.0 * sum(case when is_sla_breach then 1 else 0 end)
            / nullif(sum(case when is_delivered then 1 else 0 end), 0), 2
        )                                                             as overall_sla_breach_rate_pct,

        -- Rate KPIs
        round(100.0 * sum(case when is_delivered then 1 else 0 end)
              / count(order_id), 2)                                   as delivery_rate_pct,
        round(100.0 * sum(case when is_cancelled then 1 else 0 end)
              / count(order_id), 2)                                   as cancellation_rate_pct

    from orders

)

select * from kpis
