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

variable "bronze_dataset_id" {
  type        = string
  description = "ID del dataset bronze"
  default     = "lab10_bronze_dataset"
}

variable "silver_dataset_id" {
  type        = string
  description = "ID del dataset silver"
  default     = "lab10_silver_dataset"
}

variable "gold_dataset_id" {
  type        = string
  description = "ID del dataset gold"
  default     = "lab10_gold_dataset"
}