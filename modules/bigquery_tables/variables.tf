variable "dataset_id" {
  description = "The ID of the bronze BigQuery dataset (raw data)"
  type        = string
}

variable "gold_dataset_id" {
  description = "The ID of the gold BigQuery dataset (aggregated views)"
  type        = string
}

variable "project_id" {
  description = "The ID of the Google Cloud project"
  type        = string
}