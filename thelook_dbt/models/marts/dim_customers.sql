WITH source AS (
    SELECT * 
    FROM {{ ref('int_users_deduplicated') }}
)
SELECT 
    user_id,
    CONCAT(first_name, ' ', last_name) as customer_name,
    email,
    age,
    gender,
    city,
    state,
    country,
    postal_code,
    traffic_source,
    created_at
FROM source