locals {
  where = join(" AND ", compact([
    "collector.name = 'cloudwatch-metric-streams'",
    "aws.ebs.VolumeId IS NOT NULL",
    var.filter == "" ? "" : "(${var.filter})",
  ]))

  thresholds = {
    burst_balance = {
      settings = var.burst_balance
      name     = "Low burst balance"
      operator = "below"
      select   = "average(aws.ebs.BurstBalance)"
    }
    queue_length = {
      settings = var.queue_length
      name     = "High queue length"
      operator = "above"
      select   = "average(aws.ebs.VolumeQueueLength)"
    }
  }
}

module "condition" {
  source   = "../alert_condition"
  for_each = { for k, v in local.thresholds : k => v if v.settings.enabled }

  account_id  = var.account_id
  policy_id   = var.policy_id
  name        = "${var.name_prefix} - ${each.value.name}"
  query       = "SELECT ${each.value.select} FROM Metric WHERE ${local.where} FACET aws.accountId, aws.ebs.VolumeId"
  runbook_url = var.runbook_url

  critical = {
    operator  = each.value.operator
    threshold = each.value.settings.critical
    duration  = each.value.settings.duration
  }

  warning = each.value.settings.warning == null ? null : {
    operator  = each.value.operator
    threshold = each.value.settings.warning
    duration  = each.value.settings.duration
  }

  aggregation_method             = "event_timer"
  aggregation_timer              = var.aggregation_timer
  expiration_duration            = 1800
  close_violations_on_expiration = true
}
