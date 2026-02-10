variable "server_name" {
  description = "SQL Server name"
  type        = string
}

variable "database_name" {
  description = "SQL Database name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "rg_name" {
  description = "Resource group name"
  type        = string
}

variable "sku_name" {
  description = "SKU name for the database"
  type        = string
  default     = "GP_S_Gen5_1"
}

variable "sql_admin_password" {
  description = "SQL administrator password"
  type        = string
  sensitive   = true
  default     = ""
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
