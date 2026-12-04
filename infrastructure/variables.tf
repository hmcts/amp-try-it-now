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

# Major version of the Azure Postgres Flexible Server. Stays at 16 unless an environment's tfvars
# overrides it, so the upgrade to 18 can go one environment at a time (sandbox, demo, aat, prod).
# Azure upgrades the server in place. It can never be downgraded, because that would create a
# new, empty server.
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

variable "log_analytics_daily_quota_gb" {
  default = 1
}

variable "alert_limit_reached" {
  description = "Create the App Insights daily cap alert as a log search alert, where the subscription has used its 100 activity log alerts"
  default     = false
}
