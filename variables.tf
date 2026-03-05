variable "project_id" {
  description = "The ID of the Google Cloud project"
  type        = string
}

variable "data_location" {
  description = "The location of the data in GCP resources"
  type        = string
  default     = "EU"
  validation {
    condition     = contains(["EU", "US", "ASIA"], var.data_location)
    error_message = "Must be EU, US, or ASIA."
  }
}

variable "bucket_name" {
  description = "Name of the GCS bucket for raw data"
  type        = string
}
