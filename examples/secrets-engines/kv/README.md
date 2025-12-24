# KV Secrets Engine Examples

This directory contains examples for working with the KV (Key-Value) secrets engine.

## Quick Setup

```bash
# Enable KV v2 at default path
vault secrets enable -version=2 kv

# Or at custom path
vault secrets enable -version=2 -path=secret kv
```

## Basic Operations

### Write Secrets

```bash
# Simple key-value
vault kv put secret/myapp password=s3cr3t

# Multiple key-values
vault kv put secret/myapp \
    username=admin \
    password=s3cr3t \
    api_key=abc123

# From file
echo '{"username":"admin","password":"s3cr3t"}' > data.json
vault kv put secret/myapp @data.json

# From stdin
cat data.json | vault kv put secret/myapp -
```

### Read Secrets

```bash
# Full secret
vault kv get secret/myapp

# Specific field
vault kv get -field=password secret/myapp

# As JSON
vault kv get -format=json secret/myapp

# Specific version
vault kv get -version=2 secret/myapp

# Extract with jq
vault kv get -format=json secret/myapp | jq -r '.data.data.password'
```

### List Secrets

```bash
# List paths
vault kv list secret/

# List recursively (requires script)
./list-recursive.sh secret/
```

### Delete/Destroy

```bash
# Soft delete (recoverable)
vault kv delete secret/myapp

# Undelete
vault kv undelete -versions=1 secret/myapp

# Destroy specific versions (permanent)
vault kv destroy -versions=1,2 secret/myapp

# Destroy all versions and metadata
vault kv metadata delete secret/myapp
```

## Version Management

```bash
# Get metadata (versions, timestamps)
vault kv metadata get secret/myapp

# Set max versions to keep
vault kv metadata put -max-versions=5 secret/myapp

# Enable check-and-set (CAS) for optimistic locking
vault kv put -cas=0 secret/myapp key=value
# cas=0 means "only if key doesn't exist"
# cas=N means "only if current version is N"
```

## Automation Script

```bash
#!/bin/bash
# rotate-api-key.sh - Rotate API key with version tracking

SECRET_PATH="secret/myapp"
NEW_KEY=$(openssl rand -hex 32)

# Get current version for CAS
CURRENT_VERSION=$(vault kv metadata get -format=json "$SECRET_PATH" | jq -r '.data.current_version')

# Update with CAS (fail if someone else updated)
vault kv put -cas=$CURRENT_VERSION "$SECRET_PATH" api_key="$NEW_KEY"

echo "API key rotated. New version: $((CURRENT_VERSION + 1))"
```

## Best Practices

1. **Use versioning** - KV v2 keeps history by default
2. **Set max versions** - Limit storage growth
3. **Use CAS for concurrent updates** - Prevent race conditions
4. **Organize paths logically** - `secret/env/app/component`
5. **Don't store large files** - Vault is for secrets, not file storage

## Path Design Patterns

```
secret/
├── production/
│   ├── payments/
│   │   ├── stripe
│   │   └── paypal
│   └── database/
│       ├── postgres
│       └── redis
├── staging/
│   └── ...
└── shared/
    └── certificates/
```

## See Also

- [E.A.T. Framework](../../cheatsheets/eat-framework.md)
- [Policy Examples](../policies/)
