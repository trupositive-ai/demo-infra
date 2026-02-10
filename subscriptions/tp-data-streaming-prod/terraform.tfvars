subscription_name = "tp-data-streaming-prod"
location          = "westeurope"

tags = {
  domain      = "data"
  environment = "prod"
  managed_by  = "terraform"
}

enable_log_analytics           = true
enable_sentinel                = true
