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
# Storage Account
# ──────────────────────────────────────────────────────────────────────
module "storage" {
  source   = "../../modules/storage"
  count    = var.enable_storage ? 1 : 0
  name     = "sthrbitest"
  location = var.location
  rg_name  = module.lz.rg_data
  tags     = var.tags
}

# ──────────────────────────────────────────────────────────────────────
# Recovery Services Vault (Backup)
# ──────────────────────────────────────────────────────────────────────
module "backup" {
  source   = "../../modules/backup"
  count    = var.enable_backup ? 1 : 0
  name     = "rsv-${var.subscription_name}"
  location = var.location
  rg_name  = module.lz.rg_backup
  tags     = var.tags
}
