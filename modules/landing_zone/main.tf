terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

resource "azurerm_resource_group" "monitoring" {
  name     = "rg-monitoring-${var.subscription_name}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "data" {
  name     = "rg-data-${var.subscription_name}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "app" {
  name     = "rg-app-${var.subscription_name}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "ai" {
  name     = "rg-ai-${var.subscription_name}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "backup" {
  name     = "rg-backup-${var.subscription_name}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "network" {
  name     = "rg-network-${var.subscription_name}"
  location = var.location
  tags     = var.tags
}
