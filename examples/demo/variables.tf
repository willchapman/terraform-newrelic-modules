variable "hostname" {
  description = "Windows hostname to alert on. Use % as a wildcard."
  type        = string
}

variable "policy_name" {
  description = "Name of the demo policy."
  type        = string
  default     = "Terraform Demo"
}

variable "runbook_url" {
  description = "Runbook URL shown on each alert."
  type        = string
  default     = null
}

variable "enable_ubuntu" {
  description = "Create the Ubuntu alerts."
  type        = bool
  default     = false
}

variable "ubuntu_hostname" {
  description = "Ubuntu hostname to alert on. Use % as a wildcard."
  type        = string
  default     = "%"
}

variable "enable_rds" {
  description = "Create the RDS alerts."
  type        = bool
  default     = false
}

variable "enable_ebs" {
  description = "Create the EBS alerts."
  type        = bool
  default     = false
}

variable "notify_emails" {
  description = "Addresses to notify. Empty creates no notifications."
  type        = list(string)
  default     = []
}
