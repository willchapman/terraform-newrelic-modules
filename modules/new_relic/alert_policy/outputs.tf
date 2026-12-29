output "id" {
  description = "Policy ID."
  value       = newrelic_alert_policy.this.id
}

output "name" {
  description = "Policy name."
  value       = newrelic_alert_policy.this.name
}
