provider "newrelic" {}

# <policy_id>:<account_id>
import {
  to = module.policy.newrelic_alert_policy.this
  id = "1234567:7654321"
}

# <policy_id>:<condition_id>:<static|baseline>
import {
  to = module.high_cpu.newrelic_nrql_alert_condition.this
  id = "1234567:2345678:static"
}

# <workflow_id>
import {
  to = module.workflow.newrelic_workflow.this
  id = "00000000-0000-0000-0000-000000000000"
}

module "policy" {
  source = "../../modules/new_relic/alert_policy"

  name                = "Existing policy"
  incident_preference = "PER_POLICY"
}

module "high_cpu" {
  source = "../../modules/new_relic/alert_condition"

  policy_id = module.policy.id
  name      = "Existing condition"
  query     = "SELECT average(cpuPercent) FROM SystemSample FACET hostname"

  critical = { threshold = 90 }
}

module "workflow" {
  source = "../../modules/new_relic/workflow"

  name        = "Existing workflow"
  policy_ids  = [module.policy.id]
  channel_ids = ["00000000-0000-0000-0000-000000000000"]
}
