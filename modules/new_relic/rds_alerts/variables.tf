variable "policy_id" {
  description = "ID of the policy that owns the conditions."
  type        = string
}

variable "name_prefix" {
  description = "Text placed before each condition name."
  type        = string
  default     = "RDS"
}

variable "filter" {
  description = "NRQL WHERE clause that narrows the instances, such as aws.rds.DBInstanceIdentifier LIKE 'app%'. Empty matches all."
  type        = string
  default     = ""
}

variable "cpu" {
  description = "CPU used, percent."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 90)
    warning  = optional(number)
    duration = optional(number, 600)
  })
  default = {}
}

variable "free_storage" {
  description = "Free storage, GiB. Not reported by Aurora."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 10)
    warning  = optional(number)
    duration = optional(number, 600)
  })
  default = {}
}

variable "freeable_memory" {
  description = "Freeable memory, GiB."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 0.25)
    warning  = optional(number)
    duration = optional(number, 600)
  })
  default = {}
}

variable "connections" {
  description = "Open connections. Disabled by default because the limit depends on instance size."
  type = object({
    enabled  = optional(bool, false)
    critical = optional(number, 500)
    warning  = optional(number)
    duration = optional(number, 600)
  })
  default = {}
}

variable "aggregation_timer" {
  description = "Seconds to wait for late CloudWatch data."
  type        = number
  default     = 120
}

variable "runbook_url" {
  description = "Runbook URL included in notifications."
  type        = string
  default     = null
}

variable "account_id" {
  description = "New Relic account ID. Defaults to the provider account."
  type        = number
  default     = null
}
