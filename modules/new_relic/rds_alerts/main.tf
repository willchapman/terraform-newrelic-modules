locals {
  where = join(" AND ", compact([
    "collector.name = 'cloudwatch-metric-streams'",
    "aws.rds.DBInstanceIdentifier IS NOT NULL",
    var.filter == "" ? "" : "(${var.filter})",
  ]))

  thresholds = {
    cpu = {
      settings = var.cpu
      name     = "High CPU"
      operator = "above"
      select   = "average(aws.rds.CPUUtilization)"
    }
    free_storage = {
      settings = var.free_storage
      name     = "Low free storage"
      operator = "below"
      select   = "average(aws.rds.FreeStorageSpace) / 1073741824"
    }
    freeable_memory = {
      settings = var.freeable_memory
      name     = "Low freeable memory"
      operator = "below"
      select   = "average(aws.rds.FreeableMemory) / 1073741824"
    }
    connections = {
      settings = var.connections
      name     = "High connections"
      operator = "above"
      select   = "average(aws.rds.DatabaseConnections)"
    }
  }
}

module "condition" {
  source   = "../alert_condition"
  for_each = { for k, v in local.thresholds : k => v if v.settings.enabled }

  account_id  = var.account_id
  policy_id   = var.policy_id
  name        = "${var.name_prefix} - ${each.value.name}"
  query       = "SELECT ${each.value.select} FROM Metric WHERE ${local.where} FACET aws.accountId, aws.rds.DBInstanceIdentifier"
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
