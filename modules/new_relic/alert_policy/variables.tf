variable "name" {
  description = "Policy name."
  type        = string
}

variable "incident_preference" {
  description = "Issue grouping: PER_POLICY, PER_CONDITION or PER_CONDITION_AND_TARGET."
  type        = string
  default     = "PER_CONDITION_AND_TARGET"

  validation {
    condition     = contains(["PER_POLICY", "PER_CONDITION", "PER_CONDITION_AND_TARGET"], var.incident_preference)
    error_message = "Must be PER_POLICY, PER_CONDITION or PER_CONDITION_AND_TARGET."
  }
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
