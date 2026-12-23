SELECT
    id AS distribution_center_id,
    name AS distribution_center_name,
    latitude,
    longitude
FROM {{ source('raw', 'distribution_centers') }}