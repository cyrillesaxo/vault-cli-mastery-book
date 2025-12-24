# Application Full Access Policy
# 
# Use Case: Applications that manage their own secrets
# Apply to: CI/CD pipelines, secret rotation jobs
#
# Usage:
#   vault policy write app-admin app-admin.hcl

# Full CRUD access to application secrets
path "secret/data/myapp/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Access to secret metadata (versions, deletion)
path "secret/metadata/myapp/*" {
  capabilities = ["read", "list", "delete"]
}

# Allow deleting specific versions
path "secret/delete/myapp/*" {
  capabilities = ["update"]
}

# Allow undeleting versions
path "secret/undelete/myapp/*" {
  capabilities = ["update"]
}

# Allow destroying versions (permanent deletion)
path "secret/destroy/myapp/*" {
  capabilities = ["update"]
}

# Token self-management
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to other application paths
path "secret/data/otherapp/*" {
  capabilities = ["deny"]
}
