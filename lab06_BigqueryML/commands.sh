bq load --source_format=CSV --skip_leading_rows=1 lab06_dataset.customer_features ../data/customer_features.csv
bq load --source_format=CSV --skip_leading_rows=1 lab06_dataset.customer_churn ../data/customer_churn.csv 
bq load --source_format=CSV --skip_leading_rows=1 lab06_dataset.customer_segmentation ../data/customer_segmentation.csv 