terraform {
  required_version = ">= 1.0.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      # Version compatible con para lo de row access policy y data catalog
      version = "~> 6.36.0" 
    }
  }
}


provider "google" {
  project = var.project_id
  region  = var.region
}
