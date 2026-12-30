mock_provider "newrelic" {}

run "policy" {
  command = apply
  module { source = "./modules/new_relic/alert_policy" }
  variables { name = "p" }

  assert {
    condition     = newrelic_alert_policy.this.incident_preference == "PER_CONDITION_AND_TARGET"
    error_message = "Unexpected default incident preference."
  }
  assert {
    condition     = output.name == "p" && output.id != ""
    error_message = "Unexpected outputs."
  }
}

run "policy_rejects_bad_preference" {
  command = plan
  module { source = "./modules/new_relic/alert_policy" }
  variables {
    name                = "p"
    incident_preference = "NOPE"
  }
  expect_failures = [var.incident_preference]
}

run "condition_static" {
  command = plan
  module { source = "./modules/new_relic/alert_condition" }
  variables {
    policy_id      = "1"
    name           = "c"
    query          = "SELECT count(*) FROM Log"
    critical       = { threshold = 5 }
    title_template = "{{conditionName}}: {{tags.hostname}}"
  }

  assert {
    condition     = newrelic_nrql_alert_condition.this.critical[0].operator == "above" && newrelic_nrql_alert_condition.this.critical[0].threshold == 5
    error_message = "Unexpected critical threshold."
  }
  assert {
    condition     = length(newrelic_nrql_alert_condition.this.warning) == 0
    error_message = "Warning should be omitted."
  }
  assert {
    condition     = newrelic_nrql_alert_condition.this.aggregation_delay == "120"
    error_message = "event_flow should set the delay."
  }
  assert {
    condition     = newrelic_nrql_alert_condition.this.title_template == "{{conditionName}}: {{tags.hostname}}"
    error_message = "Title template not set."
  }
}

run "condition_baseline_event_timer" {
  command = plan
  module { source = "./modules/new_relic/alert_condition" }
  variables {
    policy_id          = "1"
    name               = "c"
    query              = "SELECT count(*) FROM Log"
    type               = "baseline"
    baseline_direction = "upper_only"
    aggregation_method = "event_timer"
    warning            = { threshold = 3 }
  }

  assert {
    condition     = newrelic_nrql_alert_condition.this.baseline_direction == "upper_only"
    error_message = "Baseline direction not set."
  }
  assert {
    condition     = newrelic_nrql_alert_condition.this.aggregation_timer == "60"
    error_message = "event_timer should set the timer."
  }
  assert {
    condition     = length(newrelic_nrql_alert_condition.this.critical) == 0 && length(newrelic_nrql_alert_condition.this.warning) == 1
    error_message = "Only the warning threshold should be set."
  }
}

run "condition_requires_threshold" {
  command = plan
  module { source = "./modules/new_relic/alert_condition" }
  variables {
    policy_id = "1"
    name      = "c"
    query     = "SELECT count(*) FROM Log"
  }
  expect_failures = [newrelic_nrql_alert_condition.this]
}

run "condition_baseline_requires_direction" {
  command = plan
  module { source = "./modules/new_relic/alert_condition" }
  variables {
    policy_id = "1"
    name      = "c"
    query     = "SELECT count(*) FROM Log"
    type      = "baseline"
    critical  = { threshold = 3 }
  }
  expect_failures = [newrelic_nrql_alert_condition.this]
}

run "workflow" {
  command = apply
  module { source = "./modules/new_relic/workflow" }
  variables {
    name        = "w"
    policy_ids  = ["1", "2"]
    priorities  = ["CRITICAL"]
    channel_ids = ["a", "b"]
  }

  assert {
    condition     = length(one(newrelic_workflow.this.issues_filter).predicate) == 2
    error_message = "Expected policy and priority predicates."
  }
  assert {
    condition     = length(newrelic_workflow.this.destination) == 2
    error_message = "Expected two destinations."
  }
}

run "workflow_requires_predicate" {
  command = plan
  module { source = "./modules/new_relic/workflow" }
  variables {
    name        = "w"
    channel_ids = ["a"]
  }
  expect_failures = [newrelic_workflow.this]
}

run "workflow_requires_channel" {
  command = plan
  module { source = "./modules/new_relic/workflow" }
  variables {
    name        = "w"
    policy_ids  = ["1"]
    channel_ids = []
  }
  expect_failures = [var.channel_ids]
}

run "teams_new_destination" {
  command = apply
  module { source = "./modules/new_relic/msteams_notify_channel" }
  variables {
    name          = "t"
    team_id       = "team"
    channel_id    = "chan"
    security_code = "code"
  }

  assert {
    condition     = length(newrelic_notification_destination.this) == 1 && newrelic_notification_channel.this.destination_id == newrelic_notification_destination.this[0].id
    error_message = "Channel should use the created destination."
  }
}

run "teams_existing_destination" {
  command = plan
  module { source = "./modules/new_relic/msteams_notify_channel" }
  variables {
    name           = "t"
    team_id        = "team"
    channel_id     = "chan"
    destination_id = "existing"
  }

  assert {
    condition     = length(newrelic_notification_destination.this) == 0 && newrelic_notification_channel.this.destination_id == "existing"
    error_message = "Existing destination should be reused."
  }
}

run "teams_requires_code_or_destination" {
  command = plan
  module { source = "./modules/new_relic/msteams_notify_channel" }
  variables {
    name       = "t"
    team_id    = "team"
    channel_id = "chan"
  }
  expect_failures = [newrelic_notification_destination.this]
}

run "email_new_destination" {
  command = apply
  module { source = "./modules/new_relic/email_notify_channel" }
  variables {
    name   = "e"
    emails = ["a@example.com", "b@example.com"]
  }

  assert {
    condition     = one(newrelic_notification_destination.this[0].property).value == "a@example.com,b@example.com"
    error_message = "Addresses should be joined."
  }
  assert {
    condition     = newrelic_notification_channel.this.destination_id == newrelic_notification_destination.this[0].id
    error_message = "Channel should use the created destination."
  }
}

run "email_existing_destination" {
  command = plan
  module { source = "./modules/new_relic/email_notify_channel" }
  variables {
    name           = "e"
    destination_id = "existing"
  }

  assert {
    condition     = length(newrelic_notification_destination.this) == 0 && newrelic_notification_channel.this.destination_id == "existing"
    error_message = "Existing destination should be reused."
  }
}

run "email_requires_address_or_destination" {
  command = plan
  module { source = "./modules/new_relic/email_notify_channel" }
  variables { name = "e" }
  expect_failures = [newrelic_notification_channel.this]
}

run "email_rejects_bad_address" {
  command = plan
  module { source = "./modules/new_relic/email_notify_channel" }
  variables {
    name   = "e"
    emails = ["a@example.com,b@example.com"]
  }
  expect_failures = [var.emails]
}

run "webhook_new_destination" {
  command = apply
  module { source = "./modules/new_relic/webhook_notify_channel" }
  variables {
    name        = "w"
    webhook_url = "https://example.com:443/hooks/abc?sig=x/y"
  }

  assert {
    condition     = one(newrelic_notification_destination.this[0].secure_url).prefix == "https://example.com:443/" && one(newrelic_notification_destination.this[0].secure_url).secure_suffix == "hooks/abc?sig=x/y"
    error_message = "URL should be split after the host."
  }
  assert {
    condition     = newrelic_notification_channel.this.destination_id == newrelic_notification_destination.this[0].id
    error_message = "Channel should use the created destination."
  }
  assert {
    condition     = strcontains(one(newrelic_notification_channel.this.property).value, "AdaptiveCard")
    error_message = "Payload should default to the Teams card."
  }
}

run "webhook_existing_destination" {
  command = plan
  module { source = "./modules/new_relic/webhook_notify_channel" }
  variables {
    name           = "w"
    destination_id = "existing"
    payload        = "{\"title\": {{ json issueTitle }}}"
  }

  assert {
    condition     = length(newrelic_notification_destination.this) == 0 && newrelic_notification_channel.this.destination_id == "existing"
    error_message = "Existing destination should be reused."
  }
  assert {
    condition     = one(newrelic_notification_channel.this.property).value == var.payload
    error_message = "Custom payload should be used as is."
  }
}

run "webhook_requires_url_or_destination" {
  command = plan
  module { source = "./modules/new_relic/webhook_notify_channel" }
  variables { name = "w" }
  expect_failures = [newrelic_notification_destination.this]
}

run "webhook_rejects_bad_url" {
  command = plan
  module { source = "./modules/new_relic/webhook_notify_channel" }
  variables {
    name        = "w"
    webhook_url = "http://example.com/hook"
  }
  expect_failures = [var.webhook_url]
}
