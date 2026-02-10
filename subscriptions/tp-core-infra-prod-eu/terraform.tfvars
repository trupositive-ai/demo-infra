subscription_name = "tp-core-infra-prod-eu"
location          = "westeurope"

tags = {
  domain      = "core"
  environment = "prod"
  managed_by  = "terraform"
}

enable_log_analytics           = true
enable_storage                 = true
enable_cognitive_services      = true
