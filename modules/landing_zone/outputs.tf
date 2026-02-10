output "rg_monitoring" {
  description = "Name of the monitoring resource group"
  value       = azurerm_resource_group.monitoring.name
}

output "rg_data" {
  description = "Name of the data resource group"
  value       = azurerm_resource_group.data.name
}

output "rg_app" {
  description = "Name of the app resource group"
  value       = azurerm_resource_group.app.name
}

output "rg_ai" {
  description = "Name of the AI resource group"
  value       = azurerm_resource_group.ai.name
}

output "rg_backup" {
  description = "Name of the backup resource group"
  value       = azurerm_resource_group.backup.name
}

output "rg_network" {
  description = "Name of the network resource group"
  value       = azurerm_resource_group.network.name
}
