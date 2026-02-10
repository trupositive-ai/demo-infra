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
# SQL Database
# ──────────────────────────────────────────────────────────────────────
module "sql_database" {
  source        = "../../modules/sql_database"
  count         = var.enable_sql_database ? 1 : 0
  server_name   = "sql-${var.subscription_name}"
  database_name = "sqldb-${var.subscription_name}"
  location      = var.location
  rg_name       = module.lz.rg_data
  tags          = var.tags
}
