subscription_name = "tp-research-identity-prod"
location          = "westeurope"

tags = {
  domain      = "research"
  environment = "prod"
  managed_by  = "terraform"
}

enable_log_analytics           = true
enable_synapse                 = true
