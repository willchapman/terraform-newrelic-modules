provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name                = var.policy_name
  incident_preference = "PER_CONDITION_AND_TARGET"
}

module "windows" {
  source = "../../modules/new_relic/ec2_alerts/w19"

  policy_id   = module.policy.id
  name_prefix = "Demo Windows"
  filter      = "hostname LIKE '${var.hostname}'"
  runbook_url = var.runbook_url

  cpu           = { enabled = true, critical = 90, warning = 80, duration = 300 }
  memory        = { enabled = true, critical = 90, warning = 80, duration = 300 }
  disk          = { enabled = true, critical = 90, warning = 80, duration = 300 }
  not_reporting = { enabled = true, duration = 600 }
}

module "ubuntu" {
  source = "../../modules/new_relic/ec2_alerts/ubuntu"
  count  = var.enable_ubuntu ? 1 : 0

  policy_id   = module.policy.id
  name_prefix = "Demo Ubuntu"
  filter      = "hostname LIKE '${var.ubuntu_hostname}'"
  runbook_url = var.runbook_url

  cpu           = { enabled = true, critical = 90, warning = 80, duration = 300 }
  memory        = { enabled = true, critical = 90, warning = 80, duration = 300 }
  disk          = { enabled = true, critical = 90, warning = 80, duration = 300 }
  not_reporting = { enabled = true, duration = 600 }
}

module "rds" {
  source = "../../modules/new_relic/rds_alerts"
  count  = var.enable_rds ? 1 : 0

  policy_id   = module.policy.id
  name_prefix = "Demo RDS"
  runbook_url = var.runbook_url

  cpu             = { enabled = true, critical = 90, warning = 80, duration = 600 }
  free_storage    = { enabled = true, critical = 10, warning = 20, duration = 600 }
  freeable_memory = { enabled = true, critical = 0.25, warning = 0.5, duration = 600 }
  connections     = { enabled = true, critical = 500, warning = 400, duration = 600 }
}

module "ebs" {
  source = "../../modules/new_relic/ebs_alerts"
  count  = var.enable_ebs ? 1 : 0

  policy_id   = module.policy.id
  name_prefix = "Demo EBS"
  runbook_url = var.runbook_url

  burst_balance = { enabled = true, critical = 20, warning = 40, duration = 900 }
  queue_length  = { enabled = true, critical = 10, warning = 5, duration = 900 }
}

module "email" {
  source = "../../modules/new_relic/email_notify_channel"
  count  = length(var.notify_emails) > 0 ? 1 : 0

  name   = "${var.policy_name} email"
  emails = var.notify_emails
}

module "workflow" {
  source = "../../modules/new_relic/workflow"
  count  = length(var.notify_emails) > 0 ? 1 : 0

  name        = var.policy_name
  policy_ids  = [module.policy.id]
  channel_ids = [module.email[0].channel_id]
}
