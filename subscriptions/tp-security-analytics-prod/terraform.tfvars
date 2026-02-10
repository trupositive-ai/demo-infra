subscription_name = "tp-security-analytics-prod"
location          = "westeurope"

tags = {
  domain      = "security"
  environment = "prod"
  managed_by  = "terraform"
}

enable_storage                 = true
