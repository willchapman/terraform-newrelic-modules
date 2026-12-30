locals {
  create_destination = var.destination_id == null
  destination_id     = local.create_destination ? newrelic_notification_destination.this[0].id : var.destination_id
  url                = try(regex("^(https://[^/]+/)(.+)$", var.webhook_url), ["", ""])
}

resource "newrelic_notification_destination" "this" {
  count = local.create_destination ? 1 : 0

  account_id = var.account_id
  name       = coalesce(var.destination_name, var.name)
  type       = "WEBHOOK"

  secure_url {
    prefix        = local.url[0]
    secure_suffix = local.url[1]
  }

  property {
    key   = "source"
    value = "terraform"
  }

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = var.webhook_url != null
      error_message = "Set either webhook_url or destination_id."
    }
  }
}

resource "newrelic_notification_channel" "this" {
  account_id     = var.account_id
  name           = var.name
  type           = "WEBHOOK"
  destination_id = local.destination_id
  product        = "IINT"

  property {
    key   = "payload"
    value = coalesce(var.payload, file("${path.module}/teams_payload.json.hbs"))
    label = "Payload Template"
  }

  lifecycle {
    create_before_destroy = true
  }
}
