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
# Databricks Workspace
# ──────────────────────────────────────────────────────────────────────
module "databricks" {
  source   = "../../modules/databricks"
  count    = var.enable_databricks ? 1 : 0
  name     = "dbw-${var.subscription_name}"
  location = var.location
  rg_name  = module.lz.rg_data
  tags     = var.tags
}
