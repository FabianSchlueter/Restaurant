# Restaurant Terraform Project

## Motivation

I organised a kitchen tour for my team at our employer's office restaurant. During the tour we learned something interesting: meal prices on the menu stay constant, but the kitchen has to absorb fluctuating ingredient costs behind the scenes. That raised the question — how much does a meal actually cost on any given day, and how does that change over time?

I used this question as the data problem to explore **Terraform basics** and get a first peek into platform engineering. The goal was to provision a small analytics environment on Google Cloud from scratch using infrastructure-as-code.

## What It Provisions

The infrastructure follows the **Medallion architecture** with two BigQuery layers and a GCS bucket for raw data ingestion.

```
GCS Bucket  ──►  bronze (raw tables)  ──►  gold (aggregated views)
```

### Bronze layer — raw data

Dataset: `bronze`

| Table | Description |
|-------|-------------|
| `meal_ingredients` | Ingredient quantities per meal in kg |
| `ingredients_price` | Ingredient prices per kg, by date |

### Gold layer — analytics-ready

Dataset: `gold`

| View | Description |
|------|-------------|
| `meal_cost_daily` | Total cost per meal per day, joined from the bronze tables |

The view calculates:
```sql
SUM(amount * price)  -- per meal, per day
```

### GCS Bucket

Stores the raw CSV files before they are loaded into BigQuery.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│  Google Cloud Project                               │
│                                                     │
│  GCS Bucket (raw CSVs)                              │
│       │                                             │
│       ▼                                             │
│  BigQuery: bronze                                   │
│  ├── meal_ingredients   (ingredient qty per meal)   │
│  └── ingredients_price  (ingredient price per date) │
│       │                                             │
│       ▼                                             │
│  BigQuery: gold                                     │
│  └── meal_cost_daily    (total cost per meal/date)  │
│                                                     │
└─────────────────────────────────────────────────────┘
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- A Google Cloud project with billing enabled
- [Google Cloud CLI](https://cloud.google.com/sdk/docs/install) installed and authenticated

## Setup

1. Authenticate with GCP:
   ```bash
   gcloud auth application-default login
   ```

2. Enable required APIs:
   ```bash
   gcloud services enable bigquery.googleapis.com storage.googleapis.com
   ```

3. Copy the example variables file and fill in your values:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

   ```hcl
   project_id  = "your-gcp-project-id"
   bucket_name = "your-unique-bucket-name"
   ```

4. Initialize and apply:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Loading Sample Data

After provisioning, upload the CSV files to the GCS bucket:

```bash
gsutil cp data_ingredients_price.csv gs://YOUR_BUCKET_NAME/
gsutil cp data_meal_ingredients.csv gs://YOUR_BUCKET_NAME/
```

Then load them into the bronze dataset via the BigQuery Console or `bq load`:

```bash
bq load --source_format=CSV --skip_leading_rows=1 \
  bronze.ingredients_price gs://YOUR_BUCKET_NAME/data_ingredients_price.csv

bq load --source_format=CSV --skip_leading_rows=1 \
  bronze.meal_ingredients gs://YOUR_BUCKET_NAME/data_meal_ingredients.csv
```

Once loaded, the `gold.meal_cost_daily` view is queryable immediately.

## Variables

| Name | Description | Default |
|------|-------------|---------|
| `project_id` | GCP project ID | required |
| `bucket_name` | GCS bucket name (must be globally unique) | required |
| `data_location` | GCP region for all resources | `"EU"` |

## Project Structure

```
.
├── main.tf                    # Provider, datasets, and module calls
├── variables.tf               # Variable declarations with validation
├── outputs.tf                 # Output values
├── terraform.tfvars.example   # Template for variable values
├── modules/
│   ├── bigquery_tables/       # Bronze tables and gold view definitions
│   └── gcs_bucket/            # GCS bucket definition
└── data_*.csv                 # Sample data files
```

## Notes

> **State Management**: This project uses local Terraform state. For team use or production, configure a [remote backend](https://developer.hashicorp.com/terraform/language/settings/backends/gcs).
