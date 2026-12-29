variable "policy_id" {
  description = "ID of the policy that owns the conditions."
  type        = string
}

variable "name_prefix" {
  description = "Text placed before each condition name."
  type        = string
  default     = "EC2 Windows 2019"
}

variable "filter" {
  description = "NRQL WHERE clause that narrows the hosts, such as hostname LIKE 'web%'. Empty matches all."
  type        = string
  default     = ""
}

variable "os_filter" {
  description = "NRQL WHERE clause that selects the operating system."
  type        = string
  default     = "operatingSystem = 'windows' AND windowsPlatform LIKE '%2019%'"

  validation {
    condition     = trimspace(var.os_filter) != ""
    error_message = "os_filter must not be empty."
  }
}

variable "cpu" {
  description = "CPU used, percent."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 90)
    warning  = optional(number)
    duration = optional(number, 300)
  })
  default = {}
}

variable "memory" {
  description = "Memory used, percent."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 90)
    warning  = optional(number)
    duration = optional(number, 300)
  })
  default = {}
}

variable "disk" {
  description = "Disk used per mount point, percent."
  type = object({
    enabled  = optional(bool, true)
    critical = optional(number, 90)
    warning  = optional(number)
    duration = optional(number, 300)
  })
  default = {}
}

variable "not_reporting" {
  description = "Alert when a host sends no data for duration seconds."
  type = object({
    enabled  = optional(bool, true)
    duration = optional(number, 600)
  })
  default = {}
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
