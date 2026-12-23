WITH order_items AS (
    SELECT *
    FROM {{ ref('stg_order_items') }}
),
orders AS (
    SELECT *
    FROM {{ ref('stg_orders') }}
),
product AS (
    SELECT *
    FROM {{ ref('stg_products') }}
),
distribution_centers AS (
    SELECT *
    FROM {{ ref('stg_distribution_centers') }}
)
SELECT 
    oi.order_item_id,
    oi.order_id,
    oi.user_id,
    oi.product_id,
    oi.inventory_item_id,
    oi.status AS order_item_status,
    oi.sale_price,
    oi.created_at AS item_created_at,
    oi.shipped_at AS item_shipped_at,
    oi.delivered_at AS item_delivered_at,
    oi.returned_at AS item_returned_at,
    o.status AS order_status,
    o.created_at AS order_created_at,
    o.num_of_item,
    p.product_name,
    p.category AS product_category,
    p.brand AS product_brand,
    p.cost AS product_cost,
    p.retail_price,
    p.department,
    p.sku,
    p.distribution_center_id,
    dc.distribution_center_name,
    dc.latitude AS distribution_center_latitude,
    dc.longitude AS distribution_center_longitude,
    CASE
        WHEN o.order_id IS NOT NULL THEN 'MATCHED'
        ELSE 'UNMATCHED'
    END AS order_match_status,
    CASE
        WHEN p.product_id IS NOT NULL THEN 'MATCHED'
        ELSE 'UNMATCHED'
    END AS product_match_status,
    CASE
        WHEN dc.distribution_center_id IS NOT NULL THEN 'MATCHED'
        ELSE 'UNMATCHED'
    END AS distribution_center_match_status
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
LEFT JOIN product p
    ON oi.product_id = p.product_id
LEFT JOIN distribution_centers dc
    ON p.distribution_center_id = dc.distribution_center_id