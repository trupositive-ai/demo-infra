variable "name" {
  description = "Cognitive Services account name"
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

variable "kind" {
  description = "Kind of Cognitive Service (e.g. OpenAI, CognitiveServices, TextTranslation)"
  type        = string
  default     = "CognitiveServices"
}

variable "sku_name" {
  description = "SKU name"
  type        = string
  default     = "S0"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
