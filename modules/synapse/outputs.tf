output "id" {
  description = "Synapse workspace ID"
  value       = azurerm_synapse_workspace.this.id
}

output "name" {
  description = "Synapse workspace name"
  value       = azurerm_synapse_workspace.this.name
}
