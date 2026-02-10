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

variable "enable_log_analytics" {
  description = "Enable Log Analytics Workspace"
  type        = bool
  default     = false
}

variable "enable_storage" {
  description = "Enable Storage Account"
  type        = bool
  default     = false
}

variable "enable_cognitive_services" {
  description = "Enable Cognitive Services"
  type        = bool
  default     = false
}
