output "id" {
  description = "Condition ID in the form policy_id:condition_id."
  value       = newrelic_nrql_alert_condition.this.id
}

output "entity_guid" {
  description = "Entity GUID of the condition."
  value       = newrelic_nrql_alert_condition.this.entity_guid
}
