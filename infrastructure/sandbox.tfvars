aks_subscription_id = "b72ab7b7-723f-4b18-b6f6-03b0f2c6a1bb"
pgsql_sku           = "B_Standard_B1ms"
pgsql_subnet_suffix = "expanded"
vault_name          = "amp-try-it-now-sbox"

pgsql_version = "18"

# Outside prod the cluster is shut down overnight and at weekends, when no-telemetry would otherwise fire every 15 minutes.
service_alerts_enabled      = true
no_telemetry_alert_enabled  = true
alert_only_in_cluster_hours = true
