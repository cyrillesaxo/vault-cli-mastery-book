# Transit Encryption Policy
# 
# Use Case: Applications using Vault for encryption-as-a-service
# Apply to: Applications that encrypt/decrypt data
#
# Usage:
#   vault policy write transit-user transit-user.hcl

# Allow encrypting data
path "transit/encrypt/myapp-key" {
  capabilities = ["update"]
}

# Allow decrypting data
path "transit/decrypt/myapp-key" {
  capabilities = ["update"]
}

# Allow rewrapping ciphertext to latest key version
path "transit/rewrap/myapp-key" {
  capabilities = ["update"]
}

# Allow reading key info (not the key itself)
path "transit/keys/myapp-key" {
  capabilities = ["read"]
}

# Token self-management
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# DENY key rotation and deletion
# Only admins should rotate/delete keys
path "transit/keys/myapp-key/rotate" {
  capabilities = ["deny"]
}

path "transit/keys/myapp-key/config" {
  capabilities = ["deny"]
}
