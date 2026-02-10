terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

resource "azurerm_maps_account" "this" {
  name                = var.name
  resource_group_name = var.rg_name
  sku_name            = "G2"
  tags                = var.tags
}
