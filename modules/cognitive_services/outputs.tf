output "id" {
  description = "Cognitive Services account ID"
  value       = azurerm_cognitive_account.this.id
}

output "endpoint" {
  description = "Cognitive Services endpoint"
  value       = azurerm_cognitive_account.this.endpoint
}
