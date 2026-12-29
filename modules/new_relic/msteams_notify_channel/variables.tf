variable "name" {
  description = "Notification channel name."
  type        = string
}

variable "team_id" {
  description = "Microsoft Teams team ID."
  type        = string
}

variable "channel_id" {
  description = "Microsoft Teams channel ID."
  type        = string
}

variable "destination_id" {
  description = "Existing Teams destination ID. Leave null to create a destination."
  type        = string
  default     = null
}

variable "security_code" {
  description = "Security code from the New Relic app in Teams. Required when creating a destination."
  type        = string
  default     = null
  sensitive   = true
}

variable "destination_name" {
  description = "Name for the created destination. Defaults to name."
  type        = string
  default     = null
}

variable "custom_details" {
  description = "Text that replaces the default notification content."
  type        = string
  default     = null
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
