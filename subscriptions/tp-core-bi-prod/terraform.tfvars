subscription_name = "tp-core-bi-prod"
location          = "westeurope"

tags = {
  domain      = "core"
  environment = "prod"
  managed_by  = "terraform"
}

enable_databricks              = true
