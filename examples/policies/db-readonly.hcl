# Database Credentials Policy
# 
# Use Case: Applications needing dynamic database credentials
# Apply to: Applications, microservices
#
# Usage:
#   vault policy write db-readonly db-readonly.hcl

# Allow reading database credentials
# This generates a new credential each time
path "database/creds/readonly" {
  capabilities = ["read"]
}

# Allow listing available database roles
path "database/roles" {
  capabilities = ["list"]
}

# Token self-management
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Allow renewing database credential leases
path "sys/leases/renew" {
  capabilities = ["update"]
}

# Note: Applications should renew credentials before they expire
# to avoid connection interruptions
