output "server_id" {
  description = "SQL Server ID"
  value       = azurerm_mssql_server.this.id
}

output "database_id" {
  description = "SQL Database ID"
  value       = azurerm_mssql_database.this.id
}
