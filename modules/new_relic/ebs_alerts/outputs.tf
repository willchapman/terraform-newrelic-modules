output "condition_ids" {
  description = "Condition IDs keyed by alert."
  value       = { for k, c in module.condition : k => c.id }
}
