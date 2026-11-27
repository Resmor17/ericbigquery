# Generalmente va el GCLOUD STORAGE y luego el BQ LOAD, pero este comando 
#   BQ LOAD es para cargar directamente desde un archivo local a Bigquery sin pasar por GCS.

bq load --source_format=CSV --skip_leading_rows=1 lab04_dataset.transactions_optimized ../data/transactions.csv

bq query --use_legacy_sql=false "SELECT customer_id, sum(amount) AS tot_spent FROM `lab04_dataset.transactions_optimized` where transaction_date = '2026-03-03' and store_id = 'STORE_B' GROUP BY customer_id"