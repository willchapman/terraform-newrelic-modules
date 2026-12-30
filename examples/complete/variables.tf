variable "environment" {
  type    = string
  default = "dev"
}

variable "host_filter" {
  type    = string
  default = ""
}

variable "teams_security_code" {
  type      = string
  sensitive = true
}

variable "teams_team_id" {
  type = string
}

variable "teams_channel_id" {
  type = string
}

variable "emails" {
  type = list(string)
}
