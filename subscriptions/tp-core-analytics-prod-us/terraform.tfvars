subscription_name = "tp-core-analytics-prod-us"
location          = "eastus"

tags = {
  domain      = "core"
  environment = "prod"
  managed_by  = "terraform"
}

enable_storage                 = true
