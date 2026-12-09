variable "product" {
  default = "amp"
}

variable "component" {}

variable "location" {
  default = "UK South"
}

variable "env" {}

variable "subscription" {}

variable "common_tags" {
  type = map(string)
}

variable "jenkins_AAD_objectId" {}

variable "team_contact" {
  default = "#amp-ci-alerts"
}

variable "aks_subscription_id" {}

variable "pgsql_sku" {
  default = "GP_Standard_D2s_v3"
}

variable "pgsql_version" {
  default = "16"
}

variable "pgsql_subnet_suffix" {
  default = null
}

variable "pgsql_public_access" {
  default = false
}

variable "vault_name" {
  description = "Override where the default product-component-env name is unwanted. Vault names are globally unique, so sandbox pins amp-try-it-now-sbox rather than -sandbox."
  default     = ""
}

variable "tenant_id" {}

variable "managed_identity_object_id" {
  default = ""
}

variable "additional_managed_identities_access" {
  type    = list(string)
  default = []
}

variable "create_managed_identity" {
  default = true
}

variable "grant_identity_vault_access" {
  description = "Give the amp identity read access to this vault. Set false only for the first apply in a new environment: the identity is created in that apply, so its id is unknown at plan."
  default     = true
}

variable "log_analytics_daily_quota_gb" {
  default = 1
}

variable "alert_limit_reached" {
  description = "Create the App Insights daily cap alert as a log search alert, where the subscription has used its 100 activity log alerts"
  default     = false
}

variable "service_alerts_enabled" {
  description = "Whether the Try It Now server error alert posts to the team Slack channel. Needs service-api-marketplace's action group in the same environment."
  default     = false
}

variable "no_telemetry_alert_enabled" {
  description = "Whether to alert when Try It Now sends no telemetry; only where it is deployed and already sends it"
  default     = false
}

variable "alert_only_in_cluster_hours" {
  description = "Only raise the no-telemetry alert while the platform runs non-prod clusters (weekdays 07:00 to 19:00 UTC)"
  default     = false
}
