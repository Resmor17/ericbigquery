WITH customers AS ( 
    SELECT * 
    FROM {{ ref('stg_customers') }} 
    ), 
    
    orders AS ( SELECT * 
    FROM {{ ref('stg_orders') }} 
    ) 
    
    SELECT 
        c.customer_id, 
        c.customer_email, 
        c.country_code, 
        COUNT(o.order_id) AS total_orders, 
        SUM(CASE WHEN o.order_status = 'completed' THEN o.order_amount ELSE 0 END) 
            AS total_spent_amount, 
        "Elic" AS CampoPrueba,
        MAX(o.order_date) AS last_order_date 
    FROM customers c LEFT JOIN orders o 
        ON c.customer_id = o.customer_id 
    GROUP BY c.customer_id, c.customer_email, c.country_code