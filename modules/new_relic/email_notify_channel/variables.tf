variable "name" {
  description = "Notification channel name."
  type        = string
}

variable "emails" {
  description = "Recipient addresses. Required when creating a destination."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for e in var.emails : can(regex("^[^@,\\s]+@[^@,\\s]+$", e))])
    error_message = "Each entry must be a single email address."
  }
}

variable "destination_id" {
  description = "Existing email destination ID. Leave null to create a destination."
  type        = string
  default     = null
}

variable "destination_name" {
  description = "Name for the created destination. Defaults to name."
  type        = string
  default     = null
}

variable "subject" {
  description = "Email subject. Supports New Relic message variables."
  type        = string
  default     = "{{issueTitle}}"
}

variable "custom_details" {
  description = "Text added to the email body."
  type        = string
  default     = null
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
