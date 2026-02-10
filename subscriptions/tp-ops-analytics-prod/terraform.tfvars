subscription_name = "tp-ops-analytics-prod"
location          = "westeurope"

tags = {
  domain      = "ops"
  environment = "prod"
  managed_by  = "terraform"
}

enable_synapse                 = true
