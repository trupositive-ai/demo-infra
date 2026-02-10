subscription_name = "tp-security-bi-prod"
location          = "westeurope"

tags = {
  domain      = "security"
  environment = "prod"
  managed_by  = "terraform"
}

enable_backup                  = true
