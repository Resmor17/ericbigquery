bq load --source_format=CSV --skip_leading_rows=1 lab07_dataset.employee_data ../data/employees.csv

# Para cambiar de usuario y lanzar la query como ese usuario
gcloud iam service-accounts keys create sa-key.json \
    --iam-account=eu-analyst@TU_PROJECT_ID.iam.gserviceaccount.com
gcloud auth activate-service-account --key-file=sa-key.json
