# Vault Administrator Policy
# 
# Use Case: Vault operators/administrators
# Apply to: Platform team, security team
#
# WARNING: This policy grants extensive access
# Use with caution and apply least privilege principles
#
# Usage:
#   vault policy write admin admin.hcl

# Manage secrets engines
path "sys/mounts/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

path "sys/mounts" {
  capabilities = ["read", "list"]
}

# Manage auth methods
path "sys/auth/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

path "sys/auth" {
  capabilities = ["read", "list"]
}

# Manage policies
path "sys/policies/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "sys/policies" {
  capabilities = ["read", "list"]
}

# Legacy policy path
path "sys/policy/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Manage audit devices
path "sys/audit/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

path "sys/audit" {
  capabilities = ["read", "list"]
}

# Read system health
path "sys/health" {
  capabilities = ["read", "sudo"]
}

# Read replication status
path "sys/replication/*" {
  capabilities = ["read"]
}

# Manage leases
path "sys/leases/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Generate root token (requires unseal keys)
path "sys/generate-root/*" {
  capabilities = ["create", "read", "update", "delete"]
}

# Access to all secrets (be careful!)
path "secret/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Access to all auth configs
path "auth/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Token management
path "auth/token/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Transit key management
path "transit/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Database secrets engine management
path "database/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# PKI management
path "pki/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

path "pki_int/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Identity management
path "identity/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# EXPLICITLY DENY sensitive operations
# Even admins shouldn't do these casually

# Deny sealing (use operator seal with unseal keys)
path "sys/seal" {
  capabilities = ["deny"]
}

# Deny step-down (causes leader election)
path "sys/step-down" {
  capabilities = ["deny"]
}
