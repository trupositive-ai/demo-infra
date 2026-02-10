subscription_name = "tp-hr-integration-prod"
location          = "westeurope"

tags = {
  domain      = "hr"
  environment = "prod"
  managed_by  = "terraform"
}

enable_cognitive_services      = true
