WITH source AS (
    SELECT *
    FROM {{ ref('int_order_items_enriched') }}
)
SELECT 
    order_item_id,
    user_id,
    product_id,
    order_id,
    distribution_center_id,
    sale_price,
    product_cost,
    retail_price,
    order_status,
    order_item_status,
    item_created_at,
    item_shipped_at,
    item_delivered_at,
    item_returned_at,
    order_created_at,
    order_match_status,
    product_match_status,
    distribution_center_match_status  
FROM source