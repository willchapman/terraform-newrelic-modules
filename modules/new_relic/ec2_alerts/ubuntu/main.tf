locals {
  where = join(" AND ", compact([
    var.os_filter,
    var.filter == "" ? "" : "(${var.filter})",
  ]))

  thresholds = {
    cpu = {
      settings = var.cpu
      name     = "High CPU"
      query    = "SELECT average(cpuPercent) FROM SystemSample WHERE ${local.where} FACET hostname"
    }
    memory = {
      settings = var.memory
      name     = "High memory"
      query    = "SELECT average(memoryUsedPercent) FROM SystemSample WHERE ${local.where} FACET hostname"
    }
    disk = {
      settings = var.disk
      name     = "High disk usage"
      query    = "SELECT average(diskUsedPercent) FROM StorageSample WHERE ${local.where} AND mountPoint NOT LIKE '/snap/%' FACET hostname, mountPoint"
    }
  }
}

module "condition" {
  source   = "../../alert_condition"
  for_each = { for k, v in local.thresholds : k => v if v.settings.enabled }

  account_id  = var.account_id
  policy_id   = var.policy_id
  name        = "${var.name_prefix} - ${each.value.name}"
  query       = each.value.query
  runbook_url = var.runbook_url

  critical = {
    threshold = each.value.settings.critical
    duration  = each.value.settings.duration
  }

  warning = each.value.settings.warning == null ? null : {
    threshold = each.value.settings.warning
    duration  = each.value.settings.duration
  }

  expiration_duration            = 600
  close_violations_on_expiration = true
}

module "not_reporting" {
  source = "../../alert_condition"
  count  = var.not_reporting.enabled ? 1 : 0

  account_id  = var.account_id
  policy_id   = var.policy_id
  name        = "${var.name_prefix} - Host not reporting"
  description = "{{tags.hostname}} stopped reporting to New Relic."
  query       = "SELECT count(*) FROM SystemSample WHERE ${local.where} FACET hostname"
  runbook_url = var.runbook_url

  critical = {
    operator  = "below"
    threshold = 1
  }

  expiration_duration            = var.not_reporting.duration
  open_violation_on_expiration   = true
  ignore_on_expected_termination = true
}
