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
# Cognitive Services
# ──────────────────────────────────────────────────────────────────────
module "cognitive_services" {
  source   = "../../modules/cognitive_services"
  count    = var.enable_cognitive_services ? 1 : 0
  name     = "cog-${var.subscription_name}"
  location = var.location
  rg_name  = module.lz.rg_ai
  tags     = var.tags
}

# ──────────────────────────────────────────────────────────────────────
# Function App (Premium)
# ──────────────────────────────────────────────────────────────────────
module "functions" {
  source               = "../../modules/functions"
  count                = var.enable_functions ? 1 : 0
  name                 = "func-${var.subscription_name}"
  plan_name            = "asp-${var.subscription_name}"
  storage_account_name = "fnfinanceapptest"
  location             = var.location
  rg_name              = module.lz.rg_app
  tags                 = var.tags
}
