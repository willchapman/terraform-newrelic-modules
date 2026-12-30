provider "newrelic" {}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name = "Ubuntu Example"
}

module "alerts" {
  source = "../../modules/new_relic/ec2_alerts/ubuntu"

  policy_id = module.policy.id
  filter    = "hostname LIKE '${var.hostname}'"

  cpu           = { critical = 90, warning = 80, duration = 300 }
  memory        = { critical = 90, warning = 80, duration = 300 }
  disk          = { critical = 90, warning = 80, duration = 300 }
  not_reporting = { duration = 600 }
}
