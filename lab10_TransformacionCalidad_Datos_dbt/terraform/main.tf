# 1. Obtener información del proyecto actual
data "google_project" "project" {}

# 1. Dataset Bronze (Capa de datos crudos) 
resource "google_bigquery_dataset" "bronze_dataset" { 
  dataset_id                  = var.bronze_dataset_id 
  project                     = var.project_id
  friendly_name               = "Lab 10 Dataset bronze"
  description                 = "Dataset para transformación de datos crudos mediante dbt"
  location                    = var.region
  default_table_expiration_ms  = 3600000 # 1 hora
}
# 1. Dataset silver 
resource "google_bigquery_dataset" "silver_dataset" { 
  dataset_id                  = var.silver_dataset_id 
  project                     = var.project_id
  friendly_name               = "Lab 10 Dataset silver"
  description                 = "Dataset para transformación de datos de nivel intermedio mediante dbt"
  location                    = var.region
  default_table_expiration_ms  = 3600000 # 1 hora
}
# 3. Dataset Gold 
resource "google_bigquery_dataset" "gold_dataset" { 
  dataset_id                  = var.gold_dataset_id 
  project                     = var.project_id
  friendly_name               = "Lab 10 Dataset gold"
  description                 = "Dataset para transformación de datos de nivel alto mediante dbt"
  location                    = var.region
  default_table_expiration_ms  = 3600000 # 1 hora
}


# 4. Creamos tabla de ejemplo 
resource "google_bigquery_table" "raw_orders" {
  dataset_id = google_bigquery_dataset.bronze_dataset.dataset_id # Referencia al dataset de BigQuery creado anteriormente
  table_id   = "raw_orders"
  schema = <<EOF
  [
    {"name": "order_id", "type": "INTEGER", "mode": "REQUIRED"},
    {"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
    {"name": "order_date", "type": "STRING", "mode": "REQUIRED"},
    {"name": "amount", "type": "FLOAT", "mode": "REQUIRED"},
    {"name": "status", "type": "STRING", "mode": "NULLABLE"}
  ]
  EOF
}
resource "google_bigquery_table" "raw_customers" {
  dataset_id = google_bigquery_dataset.bronze_dataset.dataset_id # Referencia al dataset de BigQuery creado anteriormente
  table_id   = "raw_customers"
  schema = <<EOF
  [
    {"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
    {"name": "email", "type": "STRING", "mode": "NULLABLE"},
    {"name": "country", "type": "STRING", "mode": "NULLABLE"},
    {"name": "created_at", "type": "STRING", "mode": "NULLABLE"}
  ]
  EOF
}
