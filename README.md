# terraform-newrelic-modules

Terraform modules for New Relic alerting.

| Module | Purpose |
| --- | --- |
| `alert_policy` | Alert policy |
| `alert_condition` | NRQL condition, static or baseline |
| `workflow` | Routes issues to notification channels |
| `msteams_notify_channel` | Microsoft Teams destination and channel, using the New Relic app for Teams |
| `webhook_notify_channel` | Webhook destination and channel, for a Teams workflow (Power Automate) by default |
| `email_notify_channel` | Email destination and channel |
| `ec2_alerts/ubuntu`, `ec2_alerts/w19` | CPU, memory, disk and host not reporting |
| `rds_alerts` | CPU, free storage, freeable memory, connections |
| `ebs_alerts` | Burst balance and queue length |

## Requirements

- Terraform 1.5 or later
- New Relic provider 3.61 or later, configured in the root module with `NEW_RELIC_API_KEY`, `NEW_RELIC_ACCOUNT_ID` and `NEW_RELIC_REGION`
- FedRAMP accounts: set `NEW_RELIC_REGION=GOV`, which needs provider 3.97 or later
- Behind a proxy: set `HTTPS_PROXY`. If the proxy inspects TLS, also set `NEW_RELIC_API_CACERT` for the provider and `SSL_CERT_FILE` for the import tool, each to the path of the CA bundle
- `ec2_alerts`: the New Relic infrastructure agent on each host
- `rds_alerts`, `ebs_alerts`: CloudWatch Metric Streams. New Relic does not support alerting on `aws.*` metric names from API polling.

## Usage

| Example | Shows |
| --- | --- |
| `msteams_notify` | An alert that notifies Microsoft Teams through the New Relic app |
| `webhook_notify` | An alert that notifies a Teams workflow (Power Automate) |
| `email_notify` | An alert that notifies by email |
| `windows_alerts`, `ubuntu_alerts` | Server alerts |
| `rds_alerts`, `ebs_alerts` | Database and volume alerts |
| `custom_alert` | Static and baseline alerts from any NRQL query |
| `import` | Bringing existing resources into Terraform |
| `complete`, `demo` | Everything together |

Each preset alert takes the same settings:

```hcl
cpu    = { critical = 95, warning = 85, duration = 600 }
memory = { enabled = false }
```

Use `filter` to narrow what a preset covers:

```hcl
filter = "hostname LIKE 'web%'"
```

A notification channel can belong to only one workflow. To send several workflows to the same place, reuse `destination_id` and create a channel for each.

## Webhooks

`webhook_notify_channel` sends an Adaptive Card, the format a Teams workflow expects. Set `payload` to send something else:

```hcl
payload = file("${path.module}/payload.json.hbs")
```

A webhook URL is a secret and is stored in the state file. Pass it with `TF_VAR_webhook_url`, or use `destination_id` with an existing destination so that Terraform never needs it.

## Importing existing resources

`tools/generate_imports.py` reads an account and writes the Terraform and import blocks. It needs Python 3, `NEW_RELIC_API_KEY` and `NEW_RELIC_ACCOUNT_ID`, and never changes the account.

```sh
python3 tools/generate_imports.py --list .
python3 tools/generate_imports.py team_a --policy 'Team A*'
cd team_a && terraform fmt && terraform init && terraform plan
```

Apply only when the plan shows 0 to add, 0 to change and 0 to destroy. Anything the modules cannot represent is listed as `SKIPPED` and left out.

When importing some policies at a time, workflows shared with other policies are also skipped, so that only one configuration manages each. Workflows keep their existing channel IDs. Destinations, channels and muting rules are not imported.

Once imported, removing a module block or running `terraform destroy` deletes the real alert. To stop managing something without deleting it, use `terraform state rm`.

To write an import by hand, see `examples/import`.

## Tests

```sh
terraform init && terraform test
```

Tests use a mock provider and need Terraform 1.7 or later. For the import tool, run `python3 tests/test_generate_imports.py`.
