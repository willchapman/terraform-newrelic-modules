mock_provider "newrelic" {
  mock_resource "newrelic_alert_policy" {
    defaults = { id = "1234567" }
  }
}

run "windows_alerts" {
  command = apply
  module { source = "./examples/windows_alerts" }

  assert {
    condition     = length(module.alerts.condition_ids) == 4
    error_message = "Unexpected resources."
  }
}

run "ubuntu_alerts" {
  command = apply
  module { source = "./examples/ubuntu_alerts" }

  assert {
    condition     = length(module.alerts.condition_ids) == 4
    error_message = "Unexpected resources."
  }
}

run "rds_alerts" {
  command = apply
  module { source = "./examples/rds_alerts" }

  assert {
    condition     = length(module.alerts.condition_ids) == 4
    error_message = "Unexpected resources."
  }
}

run "ebs_alerts" {
  command = apply
  module { source = "./examples/ebs_alerts" }

  assert {
    condition     = length(module.alerts.condition_ids) == 2
    error_message = "Unexpected resources."
  }
}

run "custom_alert" {
  command = apply
  module { source = "./examples/custom_alert" }

  assert {
    condition     = module.static.id != "" && module.baseline.id != ""
    error_message = "Unexpected resources."
  }
}

run "email_notify" {
  command = apply
  module { source = "./examples/email_notify" }
  variables {
    emails = ["a@example.com"]
  }

  assert {
    condition     = module.workflow.id != "" && module.email.channel_id != ""
    error_message = "Unexpected resources."
  }
}

run "msteams_notify" {
  command = apply
  module { source = "./examples/msteams_notify" }
  variables {
    security_code = "code"
    team_id       = "team"
    channel_id    = "chan"
  }

  assert {
    condition     = module.workflow.id != "" && module.teams.channel_id != ""
    error_message = "Unexpected resources."
  }
}

run "webhook_notify" {
  command = apply
  module { source = "./examples/webhook_notify" }
  variables {
    webhook_url = "https://example.com/hook"
  }

  assert {
    condition     = module.workflow.id != "" && module.webhook.channel_id != ""
    error_message = "Unexpected resources."
  }
}
