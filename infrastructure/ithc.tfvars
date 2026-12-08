# The subscription holding cft-ithc-vnet, which the postgres_network provider reads the
# delegated subnet from. Not the one the resources are created in (DCD-CNP-QA).
aks_subscription_id = "62864d44-5da9-4ae9-89e7-0cf33942fa09" # DCD-CFTAPPS-ITHC
pgsql_subnet_suffix = "expanded"

# DCD-CNP-QA already has 89 of its 100 activity log alerts.
alert_limit_reached = true

# First apply only: amp-ithc-mi does not exist yet. Remove once it does, to give it vault access.
grant_identity_vault_access = false
