WITH source AS ( 
    SELECT * FROM {{ source('bronze', 'raw_orders') }} 
    ) 
    
    SELECT 
        CAST(order_id AS INT64) AS order_id,
        CAST(customer_id AS STRING) AS customer_id,
        PARSE_DATE('%Y-%m-%d', order_date) AS order_date, 
        CAST(amount AS NUMERIC) AS order_amount, 
        LOWER(status) AS order_status 
    FROM source 
    WHERE status IS NOT NULL