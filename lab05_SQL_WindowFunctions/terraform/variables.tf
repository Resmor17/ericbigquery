variable "project_id" {
  type        = string
  description = "El ID del proyecto de Google Cloud"
  default     = "ericbigquery"
}

variable "region" {
  type        = string
  default     = "us-central1"
  description = "La región para los recursos compatibles"
}

variable "dataset_id" {
  type        = string
  default     = "lab05_dataset"
  description = "El ID del dataset de BigQuery"
}
