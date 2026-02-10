subscription_name = "tp-data-monitoring-test"
location          = "westeurope"

tags = {
  domain      = "data"
  environment = "test"
  managed_by  = "terraform"
}

enable_storage                 = true
