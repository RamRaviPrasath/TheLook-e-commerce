WITH source AS (
    SELECT *
    FROM {{ ref('stg_distribution_centers') }}
)
SELECT 
    distribution_center_id,
    distribution_center_name,
    latitude,
    longitude
FROM source