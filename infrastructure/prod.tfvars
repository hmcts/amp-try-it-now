# The subscription holding cft-prod-vnet, which the postgres_network provider reads the
# delegated subnet from. Not the one the resources are created in.
aks_subscription_id = "8cbc6f36-7c56-4963-9d36-739db5d00b27"

# amp-prod-mi is created by service-api-marketplace, so this repo reads it.
create_managed_identity = false

log_analytics_daily_quota_gb = 5

pgsql_version = "18"
pgsql_sku     = "GP_Standard_D2ds_v5"

# No-telemetry stays off until Try It Now is deployed in prod, or it would fire every 15 minutes.
service_alerts_enabled = true
