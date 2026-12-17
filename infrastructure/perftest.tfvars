# The subscription holding cft-perftest-vnet, which the postgres_network provider reads the
# delegated subnet from. Not the one the resources are created in.
aks_subscription_id = "8a07fdcd-6abd-48b3-ad88-ff737a4b9e3c" # DCD-CFTAPPS-TEST
pgsql_subnet_suffix = "expanded"

# As in ITHC, the daily cap alert is a log search alert.
alert_limit_reached = true

pgsql_version = "18"
pgsql_sku     = "GP_Standard_D2ds_v5"
