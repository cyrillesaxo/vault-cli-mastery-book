# Transit Secrets Engine Examples

Transit provides encryption-as-a-service: encrypt/decrypt data without managing keys yourself.

## Quick Setup

```bash
# Enable transit
vault secrets enable transit

# Create an encryption key
vault write -f transit/keys/myapp
```

## Encrypt Data

```bash
# Plaintext must be base64 encoded
PLAINTEXT=$(echo -n "my secret data" | base64)

# Encrypt
vault write transit/encrypt/myapp plaintext="$PLAINTEXT"

# Output:
# ciphertext    vault:v1:8SDd3WHDOjf7mq69CyCqYjBXAiQQAVZRkF...
```

## Decrypt Data

```bash
# Decrypt
vault write transit/decrypt/myapp ciphertext="vault:v1:8SDd3..."

# Output:
# plaintext    bXkgc2VjcmV0IGRhdGE=

# Decode the result
vault write -field=plaintext transit/decrypt/myapp ciphertext="vault:v1:8SDd3..." | base64 -d
# Output: my secret data
```

## Key Rotation

```bash
# Rotate key (creates new version)
vault write -f transit/keys/myapp/rotate

# Check key versions
vault read transit/keys/myapp

# Old data still decryptable!
vault write transit/decrypt/myapp ciphertext="vault:v1:..."  # v1 ciphertext still works
```

## Rewrap Ciphertext

Update ciphertext to use latest key version without decrypting:

```bash
# Rewrap to latest version
vault write transit/rewrap/myapp ciphertext="vault:v1:old..."

# Output:
# ciphertext    vault:v2:newciphertext...  # Now uses v2 key
```

## Key Configuration

```bash
# Allow key export (usually NOT recommended)
vault write transit/keys/myapp/config exportable=true

# Set minimum encryption version
vault write transit/keys/myapp/config min_encryption_version=2

# Set minimum decryption version (CAREFUL: older data unreadable!)
vault write transit/keys/myapp/config min_decryption_version=2

# Allow deletion (DANGER!)
vault write transit/keys/myapp/config deletion_allowed=true
```

## Key Types

```bash
# AES-GCM (default, symmetric)
vault write -f transit/keys/aes-key type=aes256-gcm96

# RSA (asymmetric, for signing)
vault write -f transit/keys/rsa-key type=rsa-2048

# ECDSA (asymmetric, for signing)
vault write -f transit/keys/ecdsa-key type=ecdsa-p256

# ED25519 (asymmetric, for signing)
vault write -f transit/keys/ed25519-key type=ed25519
```

## Complete Script: Encrypt/Decrypt Helper

```bash
#!/bin/bash
# transit-helper.sh - Simplify transit operations

KEY_NAME=${VAULT_TRANSIT_KEY:-myapp}

encrypt() {
    local data="$1"
    local plaintext=$(echo -n "$data" | base64)
    vault write -field=ciphertext transit/encrypt/$KEY_NAME plaintext="$plaintext"
}

decrypt() {
    local ciphertext="$1"
    vault write -field=plaintext transit/decrypt/$KEY_NAME ciphertext="$ciphertext" | base64 -d
}

case "$1" in
    encrypt)
        encrypt "$2"
        ;;
    decrypt)
        decrypt "$2"
        ;;
    *)
        echo "Usage: $0 {encrypt|decrypt} <data>"
        exit 1
        ;;
esac
```

Usage:
```bash
# Encrypt
CIPHER=$(./transit-helper.sh encrypt "secret data")

# Decrypt
./transit-helper.sh decrypt "$CIPHER"
```

## Batch Operations

```bash
# Encrypt multiple items
vault write transit/encrypt/myapp \
    batch_input='[{"plaintext":"Zmlyc3Q="},{"plaintext":"c2Vjb25k"}]'

# Decrypt multiple items
vault write transit/decrypt/myapp \
    batch_input='[{"ciphertext":"vault:v1:..."},{"ciphertext":"vault:v1:..."}]'
```

## Best Practices

1. **Never export keys** unless absolutely necessary
2. **Rotate keys regularly** (monthly or per policy)
3. **Use rewrap** to update ciphertext after rotation
4. **Set min_decryption_version** only after rewrapping all data
5. **Disable deletion** in production (`deletion_allowed=false`)
6. **Use appropriate key types** for use case (encryption vs signing)

## Security Considerations

| Risk | Mitigation |
|------|------------|
| Key exposure | Don't export; use Vault for all operations |
| Old key compromise | Regular rotation + rewrap |
| Accidental deletion | `deletion_allowed=false` |
| Unauthorized access | Strict policies (see examples/policies/) |

## See Also

- [Transit Policy Example](../policies/transit-user.hcl)
- [E.A.T. Framework](../../cheatsheets/eat-framework.md)
