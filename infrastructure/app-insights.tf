module "application_insights" {
  source = "git@github.com:hmcts/terraform-module-application-insights?ref=4.x"

  env                  = var.env
  product              = var.product
  override_name        = "${var.product}-${var.component}-${var.env}"
  resource_group_name  = azurerm_resource_group.rg.name
  location             = var.location
  application_type     = "java"
  sampling_percentage  = 100
  daily_data_cap_in_gb = var.log_analytics_daily_quota_gb
  alert_limit_reached  = var.alert_limit_reached
  common_tags          = local.tags
}

moved {
  from = azurerm_application_insights.this
  to   = module.application_insights.azurerm_application_insights.this
}

# The resource group lock refuses deletes, so stop managing the old workspace instead of destroying it.
removed {
  from = azurerm_log_analytics_workspace.this

  lifecycle {
    destroy = false
  }
}

# Whole agent config as one secret, so each environment points APPLICATIONINSIGHTS_CONFIGURATION_FILE at its own mount path.
resource "azurerm_key_vault_secret" "app_insights_config" {
  name = "app-insights-config"
  value = jsonencode({
    connectionString = module.application_insights.connection_string
    role             = { name = "${var.product}-${var.component}" }
    sampling = {
      percentage = 100
      overrides = [{
        telemetryType = "request"
        attributes    = [{ key = "http.url", value = "https?://[^/]+/health.*", matchType = "regexp" }]
        percentage    = 1
      }]
    }
  })
  key_vault_id = module.vault.key_vault_id
  depends_on   = [module.vault]
}
