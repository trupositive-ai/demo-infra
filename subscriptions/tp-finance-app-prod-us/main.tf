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
# Azure Maps
# ──────────────────────────────────────────────────────────────────────
module "azure_maps" {
  source  = "../../modules/azure_maps"
  count   = var.enable_azure_maps ? 1 : 0
  name    = "maps-${var.subscription_name}"
  rg_name = module.lz.rg_app
  tags    = var.tags
}
