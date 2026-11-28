# 1. Configuración de provider de Google Cloud
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0"
    }
  }

  # ESTE ES EL BLOQUE CLAVE PARA CI/CD (Estado remoto en GCS) 
  backend "gcs" {
    bucket = "ericbigquery-tfstate"
    prefix = "terraform/state/lab12"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}


# 2. Variable para el ID del proyecto
variable "project_id" {
  description = "ID del proyecto de GCP"
  type        = string
  default     = "ericbigquery"
}

# Variable para la región
variable "region" {
  description = "Región principal de los recursos"
  type        = string
  default     = "us-central1"
}

# 3. Crea el recurso de dataset en BigQuery
resource "google_bigquery_dataset" "lab12_dataset" {
  dataset_id                 = "lab12_dataset"
  friendly_name              = "Lab 12 Dataset"
  description                = "Dataset de producción para orquestación de pipelines de CI/CD"
  project                    = var.project_id
  location                   = var.region
  delete_contents_on_destroy = true # Siempre va en false para no borrar nada por error
}
/*
Estos son os pasos que se hacen con los comandos de commands.sh
# 4. Crea el recurso de service account para CI/CD (Para github actions)
# Tambien se puede crear en la consola de GCP y luego descargar la llave json para ser usada
resource "google_service_account" "cicd_sa" {
    account_id   = "github-actions-runner"
    display_name = "Service Account para CI/CD de Github Actions"
    description  = "Usada por el pipeline para ingestar datos y correr dbt"
}   

# 5. Asignación de permisos IAM a la service account para BigQuery y GCS
# Editor
resource "google_project_iam_member" "sa_q_editor" {
    project = var.project_id
    role    = "roles/bigquery.dataEditor"
    member  = "serviceAccount:${google_service_account.cicd_sa.email}"
}
# Usuario
resource "google_project_iam_member" "sa_bq_user" {
    project = var.project_id
    role    = "roles/bigquery.user"
    member  = "serviceAccount:${google_service_account.cicd_sa.email}"
}

# 6. Outputs: Muestran el correo de la service account y el ID del dataset creado
output "service_account_email" {
    value = google_service_account.cicd_sa.email
    description = "Correo de la service account para CI/CD de Github Actions"
}
*/