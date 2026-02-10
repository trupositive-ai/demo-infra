terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  workspace_id = var.law_id
}
