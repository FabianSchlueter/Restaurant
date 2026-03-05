resource "google_storage_bucket" "gcs_bucket" {
  name          = var.bucket_name
  location      = var.data_location
  force_destroy = true

  uniform_bucket_level_access = true

  labels = {
    environment = "dev"
    project     = "restaurant"
  }
}
