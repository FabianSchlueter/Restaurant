resource "google_bigquery_table" "meal_ingredients" {
  dataset_id  = var.dataset_id
  table_id    = "meal_ingredients"
  description = "Ingredients used in meals and amount in kilograms."

  deletion_protection = false

  labels = {
    environment = "dev"
    project     = "restaurant"
  }

  schema = jsonencode([
    {
      name = "ingredient_name"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "meal_name"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "amount"
      type = "FLOAT"
      mode = "REQUIRED"
    }
  ])
}

resource "google_bigquery_table" "ingredients_price" {
  dataset_id  = var.dataset_id
  table_id    = "ingredients_price"
  description = "Ingredients price per kilogram."

  deletion_protection = false

  labels = {
    environment = "dev"
    project     = "restaurant"
  }

  schema = jsonencode([
    {
      name = "ingredient_name"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "price"
      type = "FLOAT"
      mode = "REQUIRED"
    },
    {
      name = "date"
      type = "DATE"
      mode = "REQUIRED"
    }
  ])
}

resource "google_bigquery_table" "meal_cost_daily" {
  dataset_id  = var.gold_dataset_id
  table_id    = "meal_cost_daily"
  description = "Daily cost per meal, calculated from ingredient prices and quantities."

  deletion_protection = false

  labels = {
    environment = "dev"
    project     = "restaurant"
  }

  view {
    query          = <<-EOT
      SELECT
        mi.meal_name,
        ip.date,
        SUM(mi.amount * ip.price) AS total_cost
      FROM `${var.project_id}.bronze.meal_ingredients` mi
      JOIN `${var.project_id}.bronze.ingredients_price` ip
        ON mi.ingredient_name = ip.ingredient_name
      GROUP BY mi.meal_name, ip.date
      ORDER BY ip.date, mi.meal_name
    EOT
    use_legacy_sql = false
  }

  depends_on = [
    google_bigquery_table.meal_ingredients,
    google_bigquery_table.ingredients_price,
  ]
}
