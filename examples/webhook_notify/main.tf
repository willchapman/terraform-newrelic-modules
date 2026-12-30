provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "Webhook Example"
}

module "high_cpu" {
  source = "../../modules/new_relic/alert_condition"

  policy_id = module.policy.id
  name      = "High CPU"
  query     = "SELECT average(cpuPercent) FROM SystemSample FACET hostname"

  critical = { threshold = 90 }
}

module "webhook" {
  source = "../../modules/new_relic/webhook_notify_channel"

  name        = "webhook-example"
  webhook_url = var.webhook_url
}

module "workflow" {
  source = "../../modules/new_relic/workflow"

  name        = "Webhook Example"
  policy_ids  = [module.policy.id]
  channel_ids = [module.webhook.channel_id]
}
