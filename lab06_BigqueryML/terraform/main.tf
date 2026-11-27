resource "google_bigquery_dataset" "dataset" {
  dataset_id                  = var.dataset_id
  friendly_name               = "Lab 06 Dataset"
  description                 = "Dataset creado para el Laboratorio 3 del Curso de BigQuery"
  location                    = "US"
  default_table_expiration_ms = 3600000 # 1 hora para evitar costes no deseados
}

# Genera la base con el esquema, es el que hemos visto en los labs anteriores
resource "google_bigquery_table" "customer_features" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "customer_features"
schema = <<EOF
[
{"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
{"name": "age", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "loyalty_years", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "total_previous_orders", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "yearly_spend", "type": "FLOAT", "mode": "REQUIRED"}
]
EOF
}

# Genera la base con el esquema, es el que hemos visto en los labs anteriores
resource "google_bigquery_table" "customer_churn" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "customer_churn"
schema = <<EOF
[
{"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
{"name": "total_purchases", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "avg_purchase_amount", "type": "FLOAT", "mode": "REQUIRED"},
{"name": "days_since_last_purchase", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "support_tickets", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "will_repurchase", "type": "INTEGER", "mode": "REQUIRED"}
]
EOF
}

resource "google_bigquery_table" "customer_segmentation" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "customer_segmentation"
schema = <<EOF
[
{"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
{"name": "total_spend", "type": "FLOAT", "mode": "REQUIRED"},
{"name": "purchase_frequency", "type": "INTEGER", "mode": "REQUIRED"},
{"name": "avg_basket_size", "type": "INTEGER", "mode": "REQUIRED"}
]
EOF
}