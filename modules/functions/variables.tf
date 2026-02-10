variable "name" {
  description = "Function App name"
  type        = string
}

variable "plan_name" {
  description = "App Service Plan name"
  type        = string
}

variable "storage_account_name" {
  description = "Storage account name for function app"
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

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
