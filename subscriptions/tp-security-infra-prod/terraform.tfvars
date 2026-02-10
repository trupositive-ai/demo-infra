subscription_name = "tp-security-infra-prod"
location          = "westeurope"

tags = {
  domain      = "security"
  environment = "prod"
  managed_by  = "terraform"
}

enable_log_analytics           = true
enable_cognitive_services      = true
