variable "name" {
  description = "Databricks workspace name"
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

variable "sku" {
  description = "Databricks SKU (standard, premium, trial)"
  type        = string
  default     = "standard"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
