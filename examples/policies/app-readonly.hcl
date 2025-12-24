# Application Read-Only Policy
# 
# Use Case: Applications that only need to read secrets
# Apply to: Service accounts, read-only API consumers
#
# Usage:
#   vault policy write app-readonly app-readonly.hcl

# Allow reading secrets under the application path
path "secret/data/myapp/*" {
  capabilities = ["read"]
}

# Allow listing secret paths (to discover available secrets)
path "secret/metadata/myapp/*" {
  capabilities = ["list"]
}

# Allow the application to look up its own token
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

# Allow token self-renewal
path "auth/token/renew-self" {
  capabilities = ["update"]
}
