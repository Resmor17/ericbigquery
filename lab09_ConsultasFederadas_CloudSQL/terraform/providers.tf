terraform {
  required_providers { # Define los proveedores necesarios para este proyecto de Terraform
    google = {
      source  = "hashicorp/google"
      version = ">= 6.36.0"
    }
    google-beta = { # Proveedor beta de Google Cloud para recursos que aún no están en la versión estable
      source  = "hashicorp/google-beta"
      version = ">= 6.36.0"
    }
  }
}

provider "google" {
  project = var.project_id
}

provider "google-beta" {
  project = var.project_id
}
