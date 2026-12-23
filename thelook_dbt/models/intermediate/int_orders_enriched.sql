WITH orders AS (
    SELECT *
    FROM {{ ref('stg_orders') }}
),
customers AS (
    SELECT *
    FROM {{ ref('int_users_deduplicated') }}
)
SELECT
    o.order_id,
    o.user_id,
    o.status AS order_status,
    o.gender AS order_gender,
    o.created_at AS order_created_at,
    o.returned_at AS order_returned_at,
    o.shipped_at AS order_shipped_at,
    o.delivered_at AS order_delivered_at,
    o.num_of_item,
    c.first_name,
    c.last_name,
    c.email,
    c.age AS customer_age,
    c.gender AS customer_gender,
    c.state AS customer_state,
    c.city AS customer_city,
    c.country AS customer_country,
    c.traffic_source,
    CASE
        WHEN c.user_id IS NOT NULL THEN 'MATCHED'
        ELSE 'UNMATCHED'
    END AS customer_match_status
FROM orders o
LEFT JOIN customers c
    ON o.user_id = c.user_id