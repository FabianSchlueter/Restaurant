variable "bucket_name" {
    description = "Google Cloud Storage Bucket Name"
    type = string
}

variable "data_location" {
  description = "The location of the data in the datasets"
  type = string
  default = "EU"
}