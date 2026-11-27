-- Lineal: Evaluar las métricas de rendimiento del modelo (R2, MAE, MSE)
SELECT
  *
FROM
  ML.EVALUATE(MODEL `lab06_dataset.spend_predictor_model`);

-- Logística: Evaluar las métricas de rendimiento del modelo (R2, MAE, MSE)
SELECT * 
FROM ML.EVALUATE(MODEL `lab06_dataset.model_churn_prediction`);

-- Kmeans clustering
SELECT * 
FROM ML.CENTROIDS(MODEL `lab06_dataset.model_customer_segmentation`);