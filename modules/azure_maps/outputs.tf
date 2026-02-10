output "id" {
  description = "Azure Maps account ID"
  value       = azurerm_maps_account.this.id
}

output "primary_access_key" {
  description = "Primary access key"
  value       = azurerm_maps_account.this.primary_access_key
  sensitive   = true
}
