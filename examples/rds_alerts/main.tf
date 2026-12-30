provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "RDS Example"
}

module "alerts" {
  source = "../../modules/new_relic/rds_alerts"

  policy_id = module.policy.id
  filter    = "aws.rds.DBInstanceIdentifier LIKE '${var.instance}'"

  cpu             = { critical = 90, warning = 80, duration = 600 }
  free_storage    = { critical = 10, warning = 20, duration = 600 }
  freeable_memory = { critical = 0.25, warning = 0.5, duration = 600 }
  connections     = { enabled = true, critical = 500, warning = 400, duration = 600 }
}
