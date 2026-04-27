{{ config(materialized='table') }}

with customers as (
    select
        id as customer_id,
        first_name,
        last_name
    from {{ source('raw', 'raw_customers') }}
),

orders as (
    select
        id as order_id,
        user_id as customer_id,
        order_date,
        status
    from {{ source('raw', 'raw_orders') }}
),

payments as (
    select
        order_id,
        amount
    from {{ source('raw', 'raw_payments') }}
),

order_summary as (
    select
        customer_id,
        min(order_date) as first_order,
        max(order_date) as most_recent_order,
        count(order_id) as number_of_orders
    from orders
    group by customer_id
),

payment_summary as (
    select
        o.customer_id,
        sum(p.amount) as customer_lifetime_value
    from payments p
    join orders o on p.order_id = o.order_id
    group by o.customer_id
)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    os.first_order,
    os.most_recent_order,
    os.number_of_orders,
    ps.customer_lifetime_value
from customers c
left join order_summary os on c.customer_id = os.customer_id
left join payment_summary ps on c.customer_id = ps.customer_id
