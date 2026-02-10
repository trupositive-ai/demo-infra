terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}

# ──────────────────────────────────────────────────────────────────────
# Landing Zone (always created)
# ──────────────────────────────────────────────────────────────────────
module "lz" {
  source            = "../../modules/landing_zone"
  subscription_name = var.subscription_name
  location          = var.location
  tags              = var.tags
}

# ──────────────────────────────────────────────────────────────────────
# Log Analytics Workspace
# ──────────────────────────────────────────────────────────────────────
module "log_analytics" {
  source   = "../../modules/log_analytics"
  count    = var.enable_log_analytics ? 1 : 0
  name     = "law-${var.subscription_name}"
  location = var.location
  rg_name  = module.lz.rg_monitoring
  tags     = var.tags
}

# ──────────────────────────────────────────────────────────────────────
# Microsoft Sentinel (on top of Log Analytics)
# ──────────────────────────────────────────────────────────────────────
module "sentinel" {
  source = "../../modules/sentinel"
  count  = var.enable_sentinel ? 1 : 0
  law_id = module.log_analytics[0].id
}
