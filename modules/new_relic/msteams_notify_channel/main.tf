locals {
  create_destination = var.destination_id == null
  destination_id     = local.create_destination ? newrelic_notification_destination.this[0].id : var.destination_id
}

resource "newrelic_notification_destination" "this" {
  count = local.create_destination ? 1 : 0

  account_id = var.account_id
  name       = coalesce(var.destination_name, var.name)
  type       = "MICROSOFT_TEAMS"

  property {
    key   = "securityCode"
    value = var.security_code
  }

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = var.security_code != null
      error_message = "Set either security_code or destination_id."
    }
  }
}

resource "newrelic_notification_channel" "this" {
  account_id     = var.account_id
  name           = var.name
  type           = "MICROSOFT_TEAMS"
  destination_id = local.destination_id
  product        = "IINT"

  property {
    key   = "teamId"
    value = var.team_id
  }

  property {
    key   = "channelId"
    value = var.channel_id
  }

  dynamic "property" {
    for_each = var.custom_details == null ? [] : [var.custom_details]
    content {
      key   = "customDetails"
      value = property.value
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
