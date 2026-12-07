aks_subscription_id = "96c274ce-846d-4e48-89a7-d528432298a7"
pgsql_sku           = "GP_Standard_D2ds_v5"
pgsql_subnet_suffix = "expanded"

alert_limit_reached = true

# Outside prod the cluster is shut down overnight and at weekends, when no-telemetry would otherwise fire every 15 minutes.
service_alerts_enabled      = true
no_telemetry_alert_enabled  = true
alert_only_in_cluster_hours = true

pgsql_version = "18"
