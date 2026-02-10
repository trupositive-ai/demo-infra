variable "subscription_name" {
  description = "Name of the Azure subscription"
  type        = string
}

variable "location" {
  description = "Primary Azure region"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "enable_sql_database" {
  description = "Enable SQL Database"
  type        = bool
  default     = false
}
