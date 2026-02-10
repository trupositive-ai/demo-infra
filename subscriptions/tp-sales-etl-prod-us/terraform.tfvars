subscription_name = "tp-sales-etl-prod-us"
location          = "eastus"

tags = {
  domain      = "sales"
  environment = "prod"
  managed_by  = "terraform"
}

enable_sql_database            = true
