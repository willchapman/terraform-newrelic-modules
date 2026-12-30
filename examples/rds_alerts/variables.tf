variable "instance" {
  description = "DB instance identifier to alert on. Use % as a wildcard."
  type        = string
  default     = "%"
}
