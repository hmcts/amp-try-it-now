# Posts to #amp-ci-alerts through the action group service-api-marketplace creates in the same environment,
# so every API Marketplace alert arrives the same way and the channel address lives in one vault.
data "azurerm_monitor_action_group" "slack" {
  count = var.service_alerts_enabled || var.no_telemetry_alert_enabled ? 1 : 0

  name                = "${var.product}-marketplace-${var.env}-slack"
  resource_group_name = "${var.product}-marketplace-${var.env}"
}

locals {
  # Outside prod the platform shuts AKS down from 20:00 to 06:30 and at weekends, so silence then is expected.
  # 07:00 to 19:00 UTC, Monday to Friday, sits inside cluster hours in both GMT and BST.
  cluster_hours = var.alert_only_in_cluster_hours ? "| where dayofweek(now()) between (1d .. 5d) and hourofday(now()) between (7 .. 18)" : ""

  # Each query returns rows only while its condition holds.
  service_alerts = {
    server-errors = {
      description = "More than 5% of Try It Now requests failed with a server error in 15 minutes."
      severity    = 2
      query       = <<-EOT
        requests
        | where url !has "/health"
        | summarize Total = count(), Errors = countif(toint(resultCode) >= 500)
        | where Total >= 20 and Errors * 100.0 / Total > 5
      EOT
    }
  }

  # Try It Now's metrics report every minute whether or not anyone is using it, so silence means it is down.
  telemetry_alerts = {
    no-telemetry = {
      description = "Try It Now has sent no telemetry for 15 minutes."
      severity    = 1
      query       = <<-EOT
        datatable(App: string) ["${var.product}-${var.component}"]
        | join kind = leftanti (union requests, customMetrics, traces | distinct App = cloud_RoleName) on App
        ${local.cluster_hours}
      EOT
    }
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "try_it_now" {
  for_each = merge(
    var.service_alerts_enabled ? local.service_alerts : {},
    var.no_telemetry_alert_enabled ? local.telemetry_alerts : {},
  )

  name                 = "${var.product}-${var.component}-${var.env}-${each.key}"
  description          = each.value.description
  resource_group_name  = azurerm_resource_group.rg.name
  location             = var.location
  scopes               = [module.application_insights.id]
  severity             = each.value.severity
  evaluation_frequency = "PT15M"
  window_duration      = "PT15M"

  criteria {
    query                   = each.value.query
    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [data.azurerm_monitor_action_group.slack[0].id]
  }

  tags = local.tags
}
