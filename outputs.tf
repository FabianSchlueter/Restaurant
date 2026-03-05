output "project_id" {
  value = var.project_id
  sensitive = true
}

output "bronze_data_location" {
  value = google_bigquery_dataset.bronze.location
}

output "bucket_name" {
  description = "Name of the GCS bucket from the gcs_bucket module"
  value       = module.gcs_bucket.bucket_name
}