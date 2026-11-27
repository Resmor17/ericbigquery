WITH source AS ( 
    SELECT * FROM {{ source('bronze', 'raw_customers') }} 
    ) 
    
    SELECT  
        CAST(customer_id AS STRING) AS customer_id, 
        LOWER(email) AS customer_email, 
        UPPER(country) AS country_code, 
        PARSE_DATE('%Y-%m-%d', created_at) AS customer_created_at 
    FROM source