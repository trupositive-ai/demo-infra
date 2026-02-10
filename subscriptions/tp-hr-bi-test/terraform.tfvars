subscription_name = "tp-hr-bi-test"
location          = "westeurope"

tags = {
  domain      = "hr"
  environment = "test"
  managed_by  = "terraform"
}

enable_storage                 = true
enable_backup                  = true
