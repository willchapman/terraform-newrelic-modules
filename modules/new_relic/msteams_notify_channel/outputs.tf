output "channel_id" {
  description = "Notification channel ID, for use in a workflow."
  value       = newrelic_notification_channel.this.id
}

output "destination_id" {
  description = "Destination ID, for reuse by other channels."
  value       = local.destination_id
}
