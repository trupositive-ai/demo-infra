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
# Synapse Workspace
# ──────────────────────────────────────────────────────────────────────
module "synapse" {
  source               = "../../modules/synapse"
  count                = var.enable_synapse ? 1 : 0
  name                 = "syn-${var.subscription_name}"
  storage_account_name = "dlmarketingmonitoringtes"
  location             = var.location
  rg_name              = module.lz.rg_data
  tags                 = var.tags
}
