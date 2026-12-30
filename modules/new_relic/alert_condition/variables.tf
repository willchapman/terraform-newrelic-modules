variable "policy_id" {
  description = "ID of the policy that owns the condition."
  type        = string
}

variable "name" {
  description = "Condition name."
  type        = string
}

variable "query" {
  description = "NRQL query to evaluate."
  type        = string
}

variable "critical" {
  description = "Critical threshold. duration is in seconds."
  type = object({
    operator    = optional(string, "above")
    threshold   = number
    duration    = optional(number, 300)
    occurrences = optional(string, "all")
  })
  default = null
}

variable "warning" {
  description = "Warning threshold. duration is in seconds."
  type = object({
    operator    = optional(string, "above")
    threshold   = number
    duration    = optional(number, 300)
    occurrences = optional(string, "all")
  })
  default = null
}

variable "type" {
  description = "Condition type: static or baseline."
  type        = string
  default     = "static"

  validation {
    condition     = contains(["static", "baseline"], var.type)
    error_message = "Must be static or baseline."
  }
}

variable "baseline_direction" {
  description = "lower_only, upper_and_lower or upper_only. Baseline conditions only."
  type        = string
  default     = null
}

variable "signal_seasonality" {
  description = "NEW_RELIC_CALCULATION, HOURLY, DAILY, WEEKLY or NONE. Baseline conditions only."
  type        = string
  default     = null
}

variable "description" {
  description = "Condition description."
  type        = string
  default     = null
}

variable "title_template" {
  description = "Handlebars template for incident titles."
  type        = string
  default     = null
}

variable "runbook_url" {
  description = "Runbook URL included in notifications."
  type        = string
  default     = null
}

variable "enabled" {
  description = "Whether the condition is enabled."
  type        = bool
  default     = true
}

variable "violation_time_limit_seconds" {
  description = "Seconds before an open incident is force-closed (300 to 2592000)."
  type        = number
  default     = 259200
}

variable "aggregation_window" {
  description = "Aggregation window in seconds."
  type        = number
  default     = 60
}

variable "aggregation_method" {
  description = "event_flow, event_timer or cadence."
  type        = string
  default     = "event_flow"

  validation {
    condition     = contains(["event_flow", "event_timer", "cadence"], var.aggregation_method)
    error_message = "Must be event_flow, event_timer or cadence."
  }
}

variable "aggregation_delay" {
  description = "Seconds to wait for late data. Used by event_flow and cadence."
  type        = number
  default     = 120
}

variable "aggregation_timer" {
  description = "Seconds to wait after each data point. Used by event_timer."
  type        = number
  default     = 60
}

variable "evaluation_delay" {
  description = "Seconds to wait before evaluating a new signal."
  type        = number
  default     = null
}

variable "slide_by" {
  description = "Sliding window step in seconds. Must be a factor of aggregation_window."
  type        = number
  default     = null
}

variable "fill_option" {
  description = "Gap filling: none, last_value or static."
  type        = string
  default     = "none"
}

variable "fill_value" {
  description = "Value used when fill_option is static."
  type        = number
  default     = null
}

variable "expiration_duration" {
  description = "Seconds without data before the signal is considered lost."
  type        = number
  default     = null
}

variable "open_violation_on_expiration" {
  description = "Open an incident when the signal is lost."
  type        = bool
  default     = false
}

variable "close_violations_on_expiration" {
  description = "Close open incidents when the signal is lost."
  type        = bool
  default     = false
}

variable "ignore_on_expected_termination" {
  description = "Skip the lost-signal incident when the entity was shut down on purpose."
  type        = bool
  default     = false
}

variable "data_account_id" {
  description = "Account to query when it differs from account_id."
  type        = number
  default     = null
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
