-- Lineal: Realizar una predicción para nuevos datos de clientes ficticios
SELECT
  predicted_yearly_spend,
  age,
  loyalty_years,
  total_previous_orders
FROM
  ML.PREDICT(
    MODEL `lab06_dataset.spend_predictor_model`,
    (
      SELECT 28 AS age, 2 AS loyalty_years, 6 AS total_previous_orders UNION ALL
      SELECT 38 AS age, 4 AS loyalty_years, 10 AS total_previous_orders
    )
  );


-- Logística: Realizar una predicción para nuevos datos de clientes ficticios
SELECT 
  predicted_will_repurchase, 
  predicted_will_repurchase_probs, 
  * FROM ML.PREDICT(
    MODEL `lab06_dataset.model_churn_prediction`, (
       SELECT 
       14 AS total_purchases, 
       110.00 AS avg_purchase_amount,
       4 AS days_since_last_purchase,
       0 AS support_tickets 
       UNION ALL 
       SELECT 
       1 AS total_purchases, 
       20.00 AS avg_purchase_amount, 
       110 AS days_since_last_purchase, 
       4 AS support_tickets ) );


-- Kmeans clustering
SELECT 
CENTROID_ID AS cluster_asignado, 
customer_id, total_spend, 
purchase_frequency 
FROM ML.PREDICT( 
  MODEL `lab06_dataset.model_customer_segmentation`, 
  TABLE `lab06_dataset.customer_segmentation` );