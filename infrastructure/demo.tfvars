aks_subscription_id = "d025fece-ce99-4df2-b7a9-b649d3ff2060"
pgsql_subnet_suffix = "expanded"

alert_limit_reached = true

pgsql_version = "18"
pgsql_sku     = "GP_Standard_D2ds_v5"

# Outside prod the cluster is shut down overnight and at weekends, when no-telemetry would otherwise fire every 15 minutes.
service_alerts_enabled      = true
no_telemetry_alert_enabled  = true
alert_only_in_cluster_hours = true
