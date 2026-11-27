# google_project - Obteniene información del proyecto para recuperar el número de proyecto 
#       de forma dinámica
# project - Es el nombre para poder referenciar y sin parámetros para que tome el proyecto 
#       actual definido
data "google_project" "project" {}

# 1. Dataset de BigQuery
resource "google_bigquery_dataset" "dataset" {
  dataset_id                  = var.dataset_id
  friendly_name               = "Lab 08 Dataset"
  description                 = "Dataset para ingesta en tiempo real con Pub/Sub"
  location                    = "US"
  default_table_expiration_ms  = 3600000 # 1 hora
}

# 2. Crea la Tabla destino (los campos deben coincidir con las claves del JSON enviado a Pub/Sub)
resource "google_bigquery_table" "realtime_events" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "realtime_events"

  schema = <<EOF
  [
    {"name": "event_id", "type": "STRING", "mode": "REQUIRED"},
    {"name": "event_type", "type": "STRING", "mode": "REQUIRED"},
    {"name": "user_id", "type": "STRING", "mode": "REQUIRED"},
    {"name": "timestamp", "type": "TIMESTAMP", "mode": "REQUIRED"}
  ]
  EOF
}

# 3. Otorgar permisos al agente de servicio de Pub/Sub para:
#        Pubsub_bq_editor - editar la tabla
#        Pubsub_bq_viewer - Leer metadatos de la tabla
# Una asignación IAM en GCP es un vínculo que dice: “este miembro (usuario, grupo, agente de servicio,
#        etc. tiene este rol dentro de este proyecto o recurso”.
# role - Permite insertar, actualizar y borrar datos en tablas de BigQuery. Es necesario para que 
#        Pub/Sub pueda escribir los mensajes que recibe en la tabla realtime_events.
# member → indica la identidad (cuenta de servicio) a la que se le asignará un rol IAM.
#        En este caso, se está usando el recurso google_project_service_identity para obtener 
#        automáticamente el correo electrónico del agente de servicio de Pub/Sub (pubsub_agent.email).
# Ese agente es el que Google crea y administra para que Pub/Sub pueda interactuar con otros 
#        servicios de GCP, como BigQuery.
resource "google_project_iam_member" "pubsub_bq_editor" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}
# role - Permite ver metadatos de datasets y tablas en BigQuery.Es necesario para que Pub/Sub 
#        entienda la estructura de la tabla destino y pueda mapear los mensajes JSON al esquema.
resource "google_project_iam_member" "pubsub_bq_viewer" {
  project = var.project_id

  role    = "roles/bigquery.metadataViewer"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

# 4. Tópico de Pub/Sub
# Crea un recurso de Pub/Sub en Google Cloud: un tópico llamado realtime_topic.
# El nombre real del tópico se toma de la variable var.topic_name (variables.tf).
# Un tópico en Pub/Sub es como un “canal” al que los productores publican mensajes.
resource "google_pubsub_topic" "realtime_topic" {
  name = var.topic_name
}

# 5. Suscripción de Pub/Sub con destino directo a BigQuery
# Declara un recurso de tipo suscripción de Pub/Sub en GCP llamaado realtime_bq_sub en Terraform.
# topic - Indica que esta suscripción está conectada al tópico que definiste antes (realtime_topic).
resource "google_pubsub_subscription" "realtime_bq_sub" {
  name  = "realtime-bq-sub"
  topic = google_pubsub_topic.realtime_topic.id

  # Configuración para ingesta directa de Pub/Sub a BigQuery
# bigquery_config → configura la suscripción para que los mensajes se escriban directamente 
#       en una tabla de BigQuery.
# table → especifica la tabla destino, en este caso realtime_events dentro del dataset 
#       que definiste, en el proyecto var.project_id.
# use_topic_schema = false → no usa el esquema del tópico, sino que espera que los mensajes 
#       JSON coincidan con el esquema de la tabla.
# write_metadata = false → evita que se agreguen columnas extras de metadatos de Pub/Sub 
#       (como ID de mensaje, atributos), manteniendo la tabla limpia.
  bigquery_config {
    table = "${var.project_id}:${google_bigquery_table.realtime_events.dataset_id}.${google_bigquery_table.realtime_events.table_id}"
    use_topic_schema = false # Permite que Pub/Sub asigne dinámicamente claves JSON al esquema de BigQuery
    use_table_schema = true # SÍ intenta mapear el contenido del JSON a tus columnas personalizadas en el main
    drop_unknown_fields = true # Ignora campos desconocidos que no esten en el esquema 
    write_metadata   = false # Desactivamos columnas extras de metadatos de Pub/Sub para mantener el esquema limpio
  }

  # Nos aseguramos de que los permisos IAM se hayan aplicado antes de crear la suscripción
 # depends_on → asegura que antes de crear la suscripción ya estén aplicados los permisos IAM
  depends_on = [
    google_project_iam_member.pubsub_bq_editor,
    google_project_iam_member.pubsub_bq_viewer
  ]
}
