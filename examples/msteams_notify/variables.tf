variable "security_code" {
  description = "Security code from the New Relic app in Teams."
  type        = string
  sensitive   = true
}

variable "team_id" {
  description = "The groupId value in the Teams channel link."
  type        = string
}

variable "channel_id" {
  description = "The 19:...@thread.tacv2 value in the Teams channel link, URL-decoded."
  type        = string
}
