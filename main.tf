terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "7.0.1"
    }
  }
}

provider "google" {
  project = var.project_id
}

resource "google_bigquery_dataset" "bronze" {
  dataset_id = "bronze"
  location   = var.data_location

  labels = {
    environment = "dev"
    project     = "restaurant"
    layer       = "bronze"
  }
}

resource "google_bigquery_dataset" "gold" {
  dataset_id = "gold"
  location   = var.data_location

  labels = {
    environment = "dev"
    project     = "restaurant"
    layer       = "gold"
  }
}

module "bigquery_tables" {
  source          = "./modules/bigquery_tables"
  dataset_id      = google_bigquery_dataset.bronze.dataset_id
  gold_dataset_id = google_bigquery_dataset.gold.dataset_id
  project_id      = var.project_id
}

module "gcs_bucket" {
  source        = "./modules/gcs_bucket"
  bucket_name   = var.bucket_name
  data_location = var.data_location
}
