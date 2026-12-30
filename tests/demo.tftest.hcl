mock_provider "newrelic" {
  mock_resource "newrelic_alert_policy" {
    defaults = { id = "1234567" }
  }
}

variables {
  hostname = "example"
}

run "windows_only" {
  command = apply
  module { source = "./examples/demo" }

  assert {
    condition     = toset(keys(output.condition_ids)) == toset(["windows_cpu", "windows_memory", "windows_disk", "windows_not_reporting"])
    error_message = "Only the Windows alerts should be created by default."
  }
}

run "everything" {
  command = apply
  module { source = "./examples/demo" }
  variables {
    enable_ubuntu = true
    enable_rds    = true
    enable_ebs    = true
  }

  assert {
    condition     = length(output.condition_ids) == 14
    error_message = "Expected 14 alerts."
  }
}

run "email_notifications" {
  command = apply
  module { source = "./examples/demo" }
  variables { notify_emails = ["a@example.com"] }

  assert {
    condition     = length(module.workflow) == 1 && length(module.email) == 1
    error_message = "An address should create the email channel and workflow."
  }
}
