provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "Teams Example"
}

module "high_cpu" {
  source = "../../modules/new_relic/alert_condition"

  policy_id = module.policy.id
  name      = "High CPU"
  query     = "SELECT average(cpuPercent) FROM SystemSample FACET hostname"

  critical = { threshold = 90 }
}

module "teams" {
  source = "../../modules/new_relic/msteams_notify_channel"

  name          = "teams-example"
  security_code = var.security_code
  team_id       = var.team_id
  channel_id    = var.channel_id
}

module "workflow" {
  source = "../../modules/new_relic/workflow"

  name        = "Teams Example"
  policy_ids  = [module.policy.id]
  channel_ids = [module.teams.channel_id]
}
