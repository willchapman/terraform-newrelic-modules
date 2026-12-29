resource "newrelic_workflow" "this" {
  account_id            = var.account_id
  name                  = var.name
  enabled               = var.enabled
  muting_rules_handling = var.muting_rules_handling

  issues_filter {
    name = var.filter_name
    type = "FILTER"

    dynamic "predicate" {
      for_each = length(var.policy_ids) == 0 ? [] : [var.policy_ids]
      content {
        attribute = "labels.policyIds"
        operator  = "EXACTLY_MATCHES"
        values    = predicate.value
      }
    }

    dynamic "predicate" {
      for_each = length(var.priorities) == 0 ? [] : [var.priorities]
      content {
        attribute = "priority"
        operator  = "EQUAL"
        values    = predicate.value
      }
    }

    dynamic "predicate" {
      for_each = var.extra_predicates
      content {
        attribute = predicate.value.attribute
        operator  = predicate.value.operator
        values    = predicate.value.values
      }
    }
  }

  dynamic "destination" {
    for_each = var.channel_ids
    content {
      channel_id            = destination.value
      notification_triggers = var.notification_triggers
    }
  }

  lifecycle {
    precondition {
      condition     = length(var.policy_ids) + length(var.priorities) + length(var.extra_predicates) > 0
      error_message = "Set at least one of policy_ids, priorities or extra_predicates."
    }
  }
}
