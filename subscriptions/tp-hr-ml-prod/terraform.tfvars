subscription_name = "tp-hr-ml-prod"
location          = "westeurope"

tags = {
  domain      = "hr"
  environment = "prod"
  managed_by  = "terraform"
}

enable_storage                 = true
