# 1. Obtener información del proyecto actual
data "google_project" "project" {}

# 1. Dataset de BigQuery
resource "google_bigquery_dataset" "dataset" {
  dataset_id                  = var.dataset_id
  friendly_name               = "Lab 09 Dataset"
  description                 = "Dataset para consulta federadas"
  location                    = "US"
  default_table_expiration_ms  = 3600000 # 1 hora
}

# 2. Crea la instancia de Cloud SQL PostgreSQL  destino (los campos deben coincidir con las claves del JSON enviado a Pub/Sub)
resource "google_sql_database_instance" "postgres_instance" {
  name             = "postgre-lab09-instance"
  database_version = "POSTGRES_15" # Versión de PostgreSQL
  region           = var.region
  deletion_protection = false # Permite eliminar la instancia sin protección

  settings {
    tier = "db-f1-micro" # Tipo de máquina pequeña para pruebas
    
    ip_configuration {
      ipv4_enabled = true # Permite conexiones externas a la instancia
      authorized_networks { # Permite conexiones desde cualquier red
        name  = "all-networks"
        value = "0.0.0.0/0"
      }
    }
  }
}

# 3. Crea la base de datos dentro de la instancia de Cloud SQL
resource "google_sql_database" "postgres_db" {
  name     = "operational_db"
  instance = google_sql_database_instance.postgres_instance.name # Referencia a la instancia de Cloud SQL creada anteriormente
  }

# 4. Crea el usuario de la base de datos
resource "google_sql_user" "postgres_user" {
  name     = "bq_user"
  instance = google_sql_database_instance.postgres_instance.name # Referencia a la instancia de Cloud SQL creada anteriormente
  password = "bq_password" # Cambia esto por una contraseña segura
}

# 5. Recurso de BigQuery Connection para conectarse a Cloud SQL
resource "google_bigquery_connection" "postgres_connection" {
  connection_id = "postgres-conn" # Identificador único para la conexión
  friendly_name = "PostgreSQL Connection"
  description   = "Conexión a Cloud SQL PostgreSQL para consultas federadas"
  location      = "US"

  cloud_sql { # Configuración específica para la conexión a Cloud SQL
    instance_id = google_sql_database_instance.postgres_instance.connection_name # Referencia a la instancia de Cloud SQL creada anteriormente
    database    = google_sql_database.postgres_db.name
    type        = "POSTGRES" # Tipo de base de datos (PostgreSQL)

    credential { # Configuración de credenciales para la conexión
      username = google_sql_user.postgres_user.name
      password = google_sql_user.postgres_user.password
    }
  }
}

# 6. Permisos IAM para que BigQuery pueda acceder a la instancia de Cloud SQL
resource "google_project_iam_member" "connection_sql_client" { # Permite que BigQuery acceda a la instancia de Cloud SQL
  project = var.project_id # Referencia al ID del proyecto de Google Cloud
  role    = "roles/cloudsql.client" # Permiso para que BigQuery pueda conectarse a Cloud SQL
  member = "serviceAccount:${google_bigquery_connection.postgres_connection.cloud_sql[0].service_account_id}"
  }

# 7. Creamos tabla de ejemplo en Bigquery para pruebas de consultas federadas
resource "google_bigquery_table" "order_summaries" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id # Referencia al dataset de BigQuery creado anteriormente
  table_id   = "order_summaries"
  schema     = <<EOF
[  
  {"name": "customer_id", "type": "STRING", "mode": "REQUIRED"},
  {"name": "total_orders", "type": "INTEGER", "mode": "REQUIRED"},
  {"name": "total_spent", "type": "FLOAT", "mode": "REQUIRED"}
]
EOF
}