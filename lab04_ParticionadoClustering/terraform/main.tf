resource "google_bigquery_dataset" "dataset" {
  dataset_id                  = var.dataset_id
  friendly_name               = "Lab 04 Dataset"
  description                 = "Dataset creado para el Laboratorio 3 del Curso de BigQuery"
  location                    = "US"
  default_table_expiration_ms = 3600000 # 1 hora para evitar costes no deseados
}

# Modificado para lab 04:Definición de la Tabla Externa en BigQuery
resource "google_bigquery_table" "transactions_optimized" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "transactions_optimized"

  # NUEVO: Particionado por fecha de transacción
  time_partitioning {
    type = "DAY"
    field = "transaction_date" # Campo de fecha para el particionado
  }

  # NUEVO: Configuración del clustering (Pueden ser hasta 4 campos)
  clustering = ["store_id"]
  schema = <<EOF
  [
    {"name": "transaction_id", "type": "INTEGER", "mode": "REQUIRED"},
    {"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
    {"name": "transaction_date", "type": "DATE", "mode": "REQUIRED"},
    {"name": "amount", "type": "FLOAT", "mode": "NULLABLE"},
    {"name": "store_id", "type": "STRING", "mode": "NULLABLE"}
  ]
  EOF
  }
