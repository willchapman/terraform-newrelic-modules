variable "policy_id" {
  description = "ID of the policy that owns the conditions."
  type        = string
}

variable "name_prefix" {
  description = "Text placed before each condition name."
  type        = string
  default     = "EBS"
}

variable "filter" {
  description = "NRQL WHERE clause that narrows the volumes, such as aws.ebs.VolumeId = 'vol-123'. Empty matches all."
  type        = string
  default     = ""
}

variable "burst_balance" {
  description = "Burst balance, percent. Reported by gp2, st1 and sc1 volumes only."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 20)
    warning  = optional(number)
    duration = optional(number, 900)
  })
  default = {}
}

variable "queue_length" {
  description = "Pending I/O operations."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 10)
    warning  = optional(number)
    duration = optional(number, 900)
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
