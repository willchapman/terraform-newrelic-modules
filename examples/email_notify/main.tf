provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "Email Example"
}

module "high_cpu" {
  source = "../../modules/new_relic/alert_condition"

  policy_id = module.policy.id
  name      = "High CPU"
  query     = "SELECT average(cpuPercent) FROM SystemSample FACET hostname"

  critical = { threshold = 90 }
}

module "email" {
  source = "../../modules/new_relic/email_notify_channel"

  name   = "email-example"
  emails = var.emails
}

module "workflow" {
  source = "../../modules/new_relic/workflow"

  name        = "Email Example"
  policy_ids  = [module.policy.id]
  channel_ids = [module.email.channel_id]
}
