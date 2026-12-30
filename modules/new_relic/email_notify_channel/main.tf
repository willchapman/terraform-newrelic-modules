locals {
  create_destination = var.destination_id == null
  destination_id     = local.create_destination ? newrelic_notification_destination.this[0].id : var.destination_id
}

resource "terraform_data" "emails" {
  input = var.emails
}

resource "newrelic_notification_destination" "this" {
  count = local.create_destination ? 1 : 0

  account_id = var.account_id
  name       = coalesce(var.destination_name, var.name)
  type       = "EMAIL"

  property {
    key   = "email"
    value = join(",", var.emails)
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [property]
    replace_triggered_by  = [terraform_data.emails]
  }
}

resource "newrelic_notification_channel" "this" {
  account_id     = var.account_id
  name           = var.name
  type           = "EMAIL"
  destination_id = local.destination_id
  product        = "IINT"

  property {
    key   = "subject"
    value = var.subject
  }

  dynamic "property" {
    for_each = var.custom_details == null ? [] : [var.custom_details]
    content {
      key   = "customDetailsEmail"
      value = property.value
    }
  }

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = var.destination_id != null || length(var.emails) > 0
      error_message = "Set either emails or destination_id."
    }
  }
}
