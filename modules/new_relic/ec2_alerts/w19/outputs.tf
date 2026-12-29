output "condition_ids" {
  description = "Condition IDs keyed by alert."
  value = merge(
    { for k, c in module.condition : k => c.id },
    { for c in module.not_reporting : "not_reporting" => c.id },
  )
}
