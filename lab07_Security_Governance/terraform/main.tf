# 1. Habilitar APIs necesarias, indica que vas a gestionar una API de GCP como IaC
# La API es datacatalog.googleapis.com y se llamará datacatalog_api de forma interna y sirve
#   para clasificar, organizar y gobernar metadatos de tus datasets y tablas en BigQuery.
#   disable_on_destroy = false → significa que si destruyes este recurso con Terraform,
#     la API no se deshabilitará automáticamente en tu proyecto.
resource "google_project_service" "datacatalog_api" {
  service            = "datacatalog.googleapis.com"
  disable_on_destroy = false
}

# 2. Crea una cuenta de servicio llamada "eu-analyst" para simular el rol analista de Europa
#        A esta cuenta se e pueden asignar permisos parra probar y simular la seguridad de los datos
# resource "google_service_account" → indica que vas a definir una cuenta de servicio en GCP.
# account_id = "eu-analyst" → es el identificador único de la cuenta dentro del proyecto.
# display_name = "EU Data Analyst" → es el nombre descriptivo que aparecerá en la consola de GCP.
resource "google_service_account" "eu_analyst" {
  account_id   = "eu-analyst"
  display_name = "EU Data Analyst"
}

# 2.1 Otorgar acceso de lectura general de BigQuery a la cuenta de servicio
# google_project_iam_member → Gestiona la asignación de un rol IAM a un miembro dentro de un proyecto
# project = var.project_id → indica el proyecto en el que se aplica la política.
# role = "roles/bigquery.user" → asigna el rol BigQuery User, permite ejecutar consultas y 
#        acceder a datasets, pero no administrar permisos avanzados.
# member = "serviceAccount:${google_service_account.eu_analyst.email}" → especifica que 
#        el rol se otorga a la cuenta de servicio eu-analyst que definiste previamente.
resource "google_project_iam_member" "bq_viewer" {
  project = var.project_id
  role    = "roles/bigquery.user"
  member  = "serviceAccount:${google_service_account.eu_analyst.email}"
}
# role = "roles/bigquery.dataViewer" → otorga el rol BigQuery Data Viewer, que permite ver 
#        las tablas y vistas en BQ, pero no modificarlos ni ejecutar consultas que creen recursos
resource "google_project_iam_member" "bq_data_viewer" {
  project = var.project_id
  role    = "roles/bigquery.dataViewer"
  member  = "serviceAccount:${google_service_account.eu_analyst.email}"
}

# 3. Dataset de BigQuery
resource "google_bigquery_dataset" "dataset" {
  dataset_id                = var.dataset_id
  friendly_name             = "Lab 07 Dataset"
  description               = "Dataset para pruebas de Seguridad y Gobernanza"
  location                  = "US"
  default_table_expiration_ms = 3600000 # 1 hora
}

# 4. Taxonomia y Etiquetas de Politica de Data Catalog (Seguridad de Columna)
# google_data_catalog_taxonomy → recurso que crea una taxonomía en Data Catalog.
# depends_on → asegura que la API de Data Catalog esté habilitada antes de crear la taxonomía.
# display_name → nombre visible: Taxonomia de Seguridad Lab 07.
# description → describe para que se usa la taxonomía
# region = "us" → la taxonomía se crea en la región US.
# activated_policy_types = ["FINE_GRAINED_ACCESS_CONTROL"] → activa el control de acceso fino,
#         lo que permite aplicar etiquetas de política a nivel de columna en BigQuery.
resource "google_data_catalog_taxonomy" "security_taxonomy" {
  depends_on              = [google_project_service.datacatalog_api]
  display_name            = "Taxonomia de Seguridad Lab 07"
  description             = "Clasificacion de datos PII y confidenciales"
  region                  = "us"
  activated_policy_types  = ["FINE_GRAINED_ACCESS_CONTROL"]
}
# google_data_catalog_policy_tag → recurso que crea una etiqueta de política en Data Catalog.
# taxonomy = google_data_catalog_taxonomy.security_taxonomy.id → vincula esta etiqueta 
#          a la taxonomía de seguridad que definiste antes.
# display_name = "PII Altamente Sensible" → nombre visible de la etiqueta, pensado para 
#          marcar datos críticos.
# description → explica como se usará la etiqueta
resource "google_data_catalog_policy_tag" "pii_sensitive" {
  taxonomy    = google_data_catalog_taxonomy.security_taxonomy.id
  display_name = "PII Altamente Sensible"
  description  = "Etiqueta para datos como SSN o contraseñas"
}

# 5. Crear Tabla con Columna Protegida por la Etiqueta de Política
# dataset_id → se vincula al dataset que definiste previamente.
# table_id = "employee_data" → nombre de la tabla.
# policyTags → atributo que permite asociar una columna de BigQuery con una etiqueta 
#        de política definida en Data Catalog.
# names → lista de IDs de etiquetas de política que se aplican a esa columna.
# ${google_data_catalog_policy_tag.pii_sensitive.id} → referencia dinámica al ID de la etiqueta 
#        PII Altamente Sensible que definiste antes en Terraform. El id al final es un
# identificador único generado por GCP para esa etiqueta.
resource "google_bigquery_table" "employee_data" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "employee_data"
schema = <<EOF
[
  {"name": "emp_id", "type": "INTEGER", "mode": "REQUIRED"},
  {"name": "name", "type": "STRING", "mode": "REQUIRED"},
  {"name": "email", "type": "STRING", "mode": "NULLABLE"},
  {
    "name": "ssn", "type": "STRING", "mode": "REQUIRED",
    "policyTags": {"names": ["${google_data_catalog_policy_tag.pii_sensitive.id}"]}
  },
  {"name": "salary", "type": "FLOAT", "mode": "NULLABLE"},
  {"name": "region", "type": "STRING", "mode": "REQUIRED"}
]
EOF
}

# 6. Seguridad a nivel de Fila: Filtro para el analista de Europa
# google_bigquery_row_access_policy → recurso que crea una política de acceso a filas en una tabla
# dataset_id y table_id → indican sobre qué dataset y tabla se aplica la política (employee_data).
# policy_id = "eu_analyst_access" → nombre único de la política, puedes poner lo que quieras
# filter_predicate = "region = 'EU'" → solo permite ver las filas donde la columna region sea 'EU'.
# grantees → lista de cuentas autorizadas. En este caso, la cuenta de servicio eu-analyst.
resource "google_bigquery_row_access_policy" "eu_analyst_policy" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = google_bigquery_table.employee_data.table_id
  policy_id  = "eu_analyst_access"  
  filter_predicate = "region = 'EU'"
  grantees = ["serviceAccount:${google_service_account.eu_analyst.email}"]
}

# 7. Seguridad a nivel de Fila: Filtro para el Administrador (acceso completo)

# filter_predicate = "true" → No hay restricción de filas: el admin puede ver todas las filas
# grantees = ["user:${var.owner_email}"] → especifica qué usuario (el definido en la variable 
#         owner_email) recibe este acceso completo.
resource "google_bigquery_row_access_policy" "admin_policy" {
  dataset_id      = google_bigquery_dataset.dataset.dataset_id
  table_id        = google_bigquery_table.employee_data.table_id
  policy_id       = "admin_all_access"
  filter_predicate = "true"
  grantees        = ["user:${var.owner_email}"]
}

# grantees = ["serviceAccount:${google_service_account.eu_analyst.email}"]
#     El acceso se otorga a una cuenta de servicio (la que definiste como eu-analyst).
#     Las cuentas de servicio son identidades técnicas usadas por aplicaciones, 
#     scripts o procesos automatizados para interactuar con GCP.
# grantees = ["user:${var.owner_email}"]
#     El acceso se otorga a un usuario humano, identificado por su correo electrónico,
#     Es decir, una persona que se autentica con su cuenta de Google y entra a BigQuery 
#     desde la consola o desde su cliente.