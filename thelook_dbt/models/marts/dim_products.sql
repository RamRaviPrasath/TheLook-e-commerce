WITH source AS (
    SELECT *
    FROM {{ ref('stg_products') }}
)
SELECT 
    product_id,
    product_name,
    brand,
    category,
    department,
    cost,
    retail_price,
    sku,
    distribution_center_id
FROM source