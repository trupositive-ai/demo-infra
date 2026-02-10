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
# Data Factory
# ──────────────────────────────────────────────────────────────────────
module "data_factory" {
  source   = "../../modules/data_factory"
  count    = var.enable_data_factory ? 1 : 0
  name     = "adf-${var.subscription_name}"
  location = var.location
  rg_name  = module.lz.rg_data
  tags     = var.tags
}
