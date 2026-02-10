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
# Synapse Workspace
# ──────────────────────────────────────────────────────────────────────
module "synapse" {
  source               = "../../modules/synapse"
  count                = var.enable_synapse ? 1 : 0
  name                 = "syn-${var.subscription_name}"
  storage_account_name = "dlresearchidentityprod"
  location             = var.location
  rg_name              = module.lz.rg_data
  tags                 = var.tags
}
