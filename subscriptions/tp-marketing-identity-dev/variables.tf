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

variable "enable_synapse" {
  description = "Enable Synapse Workspace"
  type        = bool
  default     = false
}
