WITH source AS (
    SELECT *
    FROM {{ ref('stg_users') }}
    WHERE user_id IS NOT NULL
),
ranked AS (
    SELECT 
        *,
        ROW_NUMBER() OVER(
            PARTITION BY user_id 
            ORDER BY created_at DESC NULLS LAST
        ) AS rn
    FROM source
)
SELECT
    user_id,
    first_name,
    last_name,
    email,
    age,
    gender,
    state,
    city,
    country,
    postal_code,
    traffic_source,
    created_at
FROM ranked
WHERE rn = 1