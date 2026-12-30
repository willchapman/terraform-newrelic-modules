provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "Infrastructure - ${var.environment}"
}

module "ec2_ubuntu" {
  source = "../../modules/new_relic/ec2_alerts/ubuntu"

  policy_id = module.policy.id
  filter    = var.host_filter

  cpu  = { critical = 95, warning = 85 }
  disk = { critical = 85 }
}

module "ec2_w19" {
  source = "../../modules/new_relic/ec2_alerts/w19"

  policy_id = module.policy.id
  filter    = var.host_filter
}

module "rds" {
  source = "../../modules/new_relic/rds_alerts"

  policy_id    = module.policy.id
  free_storage = { critical = 20 }
}

module "ebs" {
  source = "../../modules/new_relic/ebs_alerts"

  policy_id = module.policy.id
}

module "error_logs" {
  source = "../../modules/new_relic/alert_condition"

  policy_id = module.policy.id
  name      = "Error log volume"
  query     = "SELECT count(*) FROM Log WHERE level = 'ERROR'"

  critical = { threshold = 100 }
}

module "teams" {
  source = "../../modules/new_relic/msteams_notify_channel"

  name          = "infrastructure-alerts-${var.environment}"
  security_code = var.teams_security_code
  team_id       = var.teams_team_id
  channel_id    = var.teams_channel_id
}

module "email" {
  source = "../../modules/new_relic/email_notify_channel"

  name   = "infrastructure-email-${var.environment}"
  emails = var.emails
}

module "workflow" {
  source = "../../modules/new_relic/workflow"

  name        = "Infrastructure - ${var.environment}"
  policy_ids  = [module.policy.id]
  channel_ids = [module.teams.channel_id, module.email.channel_id]
}
