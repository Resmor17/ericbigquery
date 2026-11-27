-- Entrenar un modelo de regresión lineal para predecir 'yearly_spend'
CREATE OR REPLACE MODEL `lab06_dataset.spend_predictor_model`
OPTIONS(
  model_type='linear_reg',
  input_label_cols=['yearly_spend']
) AS
SELECT
  age,
  loyalty_years,
  total_previous_orders,
  yearly_spend
FROM
  `lab06_dataset.customer_features`;



-- Regresión logística
CREATE OR REPLACE MODEL `lab06_dataset.model_churn_prediction` 
OPTIONS( 
  model_type = 'LOGISTIC_REG', 
  input_label_cols = ['will_repurchase'] ) 
  AS SELECT 
  total_purchases,
  avg_purchase_amount, 
  days_since_last_purchase, 
  support_tickets, 
  will_repurchase 
  FROM `lab06_dataset.customer_churn`;


- Kmeans clustering
CREATE OR REPLACE MODEL `lab06_dataset.model_customer_segmentation`
OPTIONS(
  model_type = 'KMEANS', 
  num_clusters = 3 -- Definimos 3 grupos: VIP, Regular, Ocasional
   ) AS SELECT 
   total_spend, 
   purchase_frequency, 
   avg_basket_size 
   FROM `lab06_dataset.customer_segmentation`;