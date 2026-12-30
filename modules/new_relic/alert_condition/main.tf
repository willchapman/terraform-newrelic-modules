resource "newrelic_nrql_alert_condition" "this" {
  account_id  = var.account_id
  policy_id   = var.policy_id
  name        = var.name
  description = var.description
  runbook_url = var.runbook_url
  enabled     = var.enabled

  type               = var.type
  baseline_direction = var.type == "baseline" ? var.baseline_direction : null
  signal_seasonality = var.type == "baseline" ? var.signal_seasonality : null
  title_template     = var.title_template

  violation_time_limit_seconds = var.violation_time_limit_seconds

  aggregation_window = var.aggregation_window
  aggregation_method = var.aggregation_method
  aggregation_delay  = var.aggregation_method == "event_timer" ? null : var.aggregation_delay
  aggregation_timer  = var.aggregation_method == "event_timer" ? var.aggregation_timer : null
  evaluation_delay   = var.evaluation_delay
  slide_by           = var.slide_by
  fill_option        = var.fill_option
  fill_value         = var.fill_option == "static" ? var.fill_value : null

  expiration_duration            = var.expiration_duration
  open_violation_on_expiration   = var.open_violation_on_expiration
  close_violations_on_expiration = var.close_violations_on_expiration
  ignore_on_expected_termination = var.ignore_on_expected_termination

  nrql {
    query           = var.query
    data_account_id = var.data_account_id
  }

  dynamic "critical" {
    for_each = var.critical == null ? [] : [var.critical]
    content {
      operator              = critical.value.operator
      threshold             = critical.value.threshold
      threshold_duration    = critical.value.duration
      threshold_occurrences = critical.value.occurrences
    }
  }

  dynamic "warning" {
    for_each = var.warning == null ? [] : [var.warning]
    content {
      operator              = warning.value.operator
      threshold             = warning.value.threshold
      threshold_duration    = warning.value.duration
      threshold_occurrences = warning.value.occurrences
    }
  }

  lifecycle {
    precondition {
      condition     = var.critical != null || var.warning != null
      error_message = "Set at least one of critical or warning."
    }

    precondition {
      condition     = var.type != "baseline" || var.baseline_direction != null
      error_message = "baseline_direction is required when type is baseline."
    }
  }
}
