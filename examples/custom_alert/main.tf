provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "Custom Alert Example"
}

module "static" {
  source = "../../modules/new_relic/alert_condition"

  policy_id = module.policy.id
  name      = "Error log volume"
  query     = "SELECT count(*) FROM Log WHERE level = 'ERROR'"

  critical = { threshold = 100 }
}

module "baseline" {
  source = "../../modules/new_relic/alert_condition"

  policy_id          = module.policy.id
  name               = "Unusual CPU"
  query              = "SELECT average(cpuPercent) FROM SystemSample FACET hostname"
  type               = "baseline"
  baseline_direction = "upper_only"

  critical = { threshold = 3 }
}
