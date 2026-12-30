provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "EBS Example"
}

module "alerts" {
  source = "../../modules/new_relic/ebs_alerts"

  policy_id = module.policy.id

  burst_balance = { critical = 20, warning = 40, duration = 900 }
  queue_length  = { critical = 10, warning = 5, duration = 900 }
}
