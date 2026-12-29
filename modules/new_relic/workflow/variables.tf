variable "name" {
  description = "Workflow name."
  type        = string
}

variable "channel_ids" {
  description = "Notification channel IDs. A channel can belong to only one workflow."
  type        = list(string)

  validation {
    condition     = length(var.channel_ids) > 0
    error_message = "At least one channel ID is required."
  }
}

variable "policy_ids" {
  description = "Policies whose issues this workflow handles."
  type        = list(string)
  default     = []
}

variable "priorities" {
  description = "Issue priorities to match, such as CRITICAL or HIGH. Empty matches all."
  type        = list(string)
  default     = []
}

variable "extra_predicates" {
  description = "Additional filter predicates. All predicates must match."
  type = list(object({
    attribute = string
    operator  = string
    values    = list(string)
  }))
  default = []
}

variable "notification_triggers" {
  description = "Issue events that send a notification."
  type        = list(string)
  default     = ["ACTIVATED", "CLOSED"]
}

variable "muting_rules_handling" {
  description = "NOTIFY_ALL_ISSUES, DONT_NOTIFY_FULLY_MUTED_ISSUES or DONT_NOTIFY_FULLY_OR_PARTIALLY_MUTED_ISSUES."
  type        = string
  default     = "DONT_NOTIFY_FULLY_MUTED_ISSUES"

  validation {
    condition = contains([
      "NOTIFY_ALL_ISSUES",
      "DONT_NOTIFY_FULLY_MUTED_ISSUES",
      "DONT_NOTIFY_FULLY_OR_PARTIALLY_MUTED_ISSUES",
    ], var.muting_rules_handling)
    error_message = "Unsupported muting_rules_handling value."
  }
}

variable "filter_name" {
  description = "Name of the issues filter."
  type        = string
  default     = "issue-filter"
}

variable "enabled" {
  description = "Whether the workflow is enabled."
  type        = bool
  default     = true
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
