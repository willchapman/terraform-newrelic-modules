variable "name" {
  description = "Notification channel name."
  type        = string
}

variable "webhook_url" {
  description = "Webhook URL. Required when creating a destination."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.webhook_url == null || can(regex("^https://[^/\\s]+/\\S+$", var.webhook_url))
    error_message = "Must be a full https:// URL that includes a path."
  }
}

variable "destination_id" {
  description = "Existing webhook destination ID. Leave null to create a destination."
  type        = string
  default     = null
}

variable "destination_name" {
  description = "Name for the created destination. Defaults to name."
  type        = string
  default     = null
}

variable "payload" {
  description = "Message template. Defaults to an Adaptive Card for a Microsoft Teams workflow."
  type        = string
  default     = null
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
