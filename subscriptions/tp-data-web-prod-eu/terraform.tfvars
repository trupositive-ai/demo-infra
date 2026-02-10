subscription_name = "tp-data-web-prod-eu"
location          = "westeurope"

tags = {
  domain      = "data"
  environment = "prod"
  managed_by  = "terraform"
}

enable_sql_database            = true
