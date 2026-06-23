/*
  delivery_sla_analysis.sql
  -------------------------
  Monthly SLA performance by city.
  SLA threshold: 45 minutes.
  Mirrors the last-mile delivery SLA tracking done at Dunzo.
*/

with orders as (
    select * from {{ ref('stg_orders') }}
    where is_delivered = true
),

riders as (
    select * from {{ ref('stg_riders') }}
),

sla_by_city_month as (

    select
        o.city,
        o.order_month,
        count(o.order_id)                                              as total_deliveries,
        sum(case when o.is_sla_breach then 1 else 0 end)              as sla_breaches,
        round(avg(o.delivery_time_mins), 1)                           as avg_delivery_time_mins,
        min(o.delivery_time_mins)                                      as fastest_delivery_mins,
        max(o.delivery_time_mins)                                      as slowest_delivery_mins,
        round(
            100.0 * sum(case when o.is_sla_breach then 1 else 0 end)
            / count(o.order_id), 2
        )                                                              as sla_breach_rate_pct,
        round(
            100.0 * count(o.order_id)
            / sum(count(o.order_id)) over (partition by o.order_month), 2
        )                                                              as city_order_share_pct

    from orders o
    group by o.city, o.order_month

),

final as (

    select
        city,
        order_month,
        total_deliveries,
        sla_breaches,
        total_deliveries - sla_breaches                                as on_time_deliveries,
        avg_delivery_time_mins,
        fastest_delivery_mins,
        slowest_delivery_mins,
        sla_breach_rate_pct,
        city_order_share_pct,

        -- SLA health classification
        case
            when sla_breach_rate_pct > 30 then 'Critical'
            when sla_breach_rate_pct > 15 then 'At Risk'
            when sla_breach_rate_pct > 5  then 'Warning'
            else 'Healthy'
        end as sla_status,

        -- Month-over-month breach rate change
        sla_breach_rate_pct - lag(sla_breach_rate_pct) over (
            partition by city
            order by order_month
        ) as mom_breach_rate_change

    from sla_by_city_month

)

select * from final
order by order_month, city
