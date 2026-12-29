mock_provider "newrelic" {}

variables {
  policy_id = "1"
}

run "ubuntu_defaults" {
  command = apply
  module { source = "./modules/new_relic/ec2_alerts/ubuntu" }

  assert {
    condition     = toset(keys(output.condition_ids)) == toset(["cpu", "memory", "disk", "not_reporting"])
    error_message = "Unexpected default alerts."
  }
  assert {
    condition     = local.where == "operatingSystem = 'linux' AND linuxDistribution LIKE 'Ubuntu%'"
    error_message = "Unexpected WHERE clause."
  }
}

run "ubuntu_filter_and_toggles" {
  command = apply
  module { source = "./modules/new_relic/ec2_alerts/ubuntu" }
  variables {
    filter        = "hostname LIKE 'a%' OR hostname LIKE 'b%'"
    memory        = { enabled = false }
    not_reporting = { enabled = false }
    cpu           = { critical = 95, warning = 80 }
  }

  assert {
    condition     = toset(keys(output.condition_ids)) == toset(["cpu", "disk"])
    error_message = "Disabled alerts should be omitted."
  }
  assert {
    condition     = endswith(local.where, "AND (hostname LIKE 'a%' OR hostname LIKE 'b%')")
    error_message = "Filter should be parenthesized."
  }
}

run "ubuntu_rejects_empty_os_filter" {
  command = plan
  module { source = "./modules/new_relic/ec2_alerts/ubuntu" }
  variables { os_filter = "" }
  expect_failures = [var.os_filter]
}

run "w19_defaults" {
  command = apply
  module { source = "./modules/new_relic/ec2_alerts/w19" }

  assert {
    condition     = length(output.condition_ids) == 4
    error_message = "Unexpected default alerts."
  }
  assert {
    condition     = local.where == "operatingSystem = 'windows' AND windowsPlatform LIKE '%2019%'"
    error_message = "Unexpected WHERE clause."
  }
}

run "w19_rejects_empty_os_filter" {
  command = plan
  module { source = "./modules/new_relic/ec2_alerts/w19" }
  variables { os_filter = "" }
  expect_failures = [var.os_filter]
}

run "rds_defaults" {
  command = apply
  module { source = "./modules/new_relic/rds_alerts" }

  assert {
    condition     = toset(keys(output.condition_ids)) == toset(["cpu", "free_storage", "freeable_memory"])
    error_message = "Unexpected default alerts."
  }
  assert {
    condition     = strcontains(local.where, "cloudwatch-metric-streams")
    error_message = "Query should be limited to metric streams."
  }
}

run "rds_connections" {
  command = apply
  module { source = "./modules/new_relic/rds_alerts" }
  variables {
    filter      = "aws.rds.DBInstanceIdentifier LIKE 'app%'"
    connections = { enabled = true, critical = 200, warning = 150 }
  }

  assert {
    condition     = contains(keys(output.condition_ids), "connections")
    error_message = "Connections alert should be enabled."
  }
  assert {
    condition     = endswith(local.where, "AND (aws.rds.DBInstanceIdentifier LIKE 'app%')")
    error_message = "Filter should be appended."
  }
}

run "ebs_defaults" {
  command = apply
  module { source = "./modules/new_relic/ebs_alerts" }

  assert {
    condition     = toset(keys(output.condition_ids)) == toset(["burst_balance", "queue_length"])
    error_message = "Unexpected default alerts."
  }
}
