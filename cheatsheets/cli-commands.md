# Vault CLI Commands Quick Reference

> *Copy-paste ready commands for common operations*

## Environment Setup

```bash
# Required
export VAULT_ADDR='https://vault.example.com:8200'
export VAULT_TOKEN='s.xxxxxxxxxxxxxxxx'

# Optional
export VAULT_NAMESPACE='admin'           # Enterprise
export VAULT_SKIP_VERIFY='true'          # Dev only!
export VAULT_FORMAT='json'               # Default output format
```

---

## Status & Info

```bash
# Server status (seal state, version, cluster)
vault status

# Token info (current)
vault token lookup

# List all auth methods
vault auth list

# List all secrets engines
vault secrets list

# List all policies
vault policy list

# Server health check
vault operator raft list-peers  # Raft storage
```

---

## Authentication

### Token

```bash
# Login with token
vault login <token>
vault login s.xxxxxxxx

# Login with root token
vault login root
```

### UserPass

```bash
# Enable
vault auth enable userpass

# Create user
vault write auth/userpass/users/admin \
    password="changeme" \
    policies="admin"

# Login
vault login -method=userpass username=admin
```

### AppRole

```bash
# Enable
vault auth enable approle

# Create role
vault write auth/approle/role/myapp \
    token_ttl=1h \
    token_max_ttl=4h \
    policies="myapp"

# Get role ID
vault read auth/approle/role/myapp/role-id

# Generate secret ID
vault write -f auth/approle/role/myapp/secret-id

# Login
vault write auth/approle/login \
    role_id="xxx" \
    secret_id="yyy"
```

### LDAP

```bash
# Enable
vault auth enable ldap

# Configure
vault write auth/ldap/config \
    url="ldaps://ldap.example.com" \
    userdn="ou=Users,dc=example,dc=com" \
    groupdn="ou=Groups,dc=example,dc=com" \
    groupattr="cn" \
    userattr="uid" \
    binddn="cn=vault,ou=Services,dc=example,dc=com" \
    bindpass="password"

# Login
vault login -method=ldap username=admin
```

### Kubernetes

```bash
# Enable
vault auth enable kubernetes

# Configure (run inside K8s)
vault write auth/kubernetes/config \
    kubernetes_host="https://$KUBERNETES_PORT_443_TCP_ADDR:443"

# Create role
vault write auth/kubernetes/role/myapp \
    bound_service_account_names=myapp \
    bound_service_account_namespaces=default \
    policies=myapp \
    ttl=1h
```

---

## KV Secrets Engine (v2)

### Enable & Configure

```bash
# Enable KV v2
vault secrets enable -version=2 -path=secret kv

# Enable at custom path
vault secrets enable -version=2 -path=myapp kv
```

### Basic Operations

```bash
# Write
vault kv put secret/myapp password=s3cr3t api_key=abc123

# Write from file
vault kv put secret/myapp @data.json

# Read
vault kv get secret/myapp

# Read specific field
vault kv get -field=password secret/myapp

# Read as JSON
vault kv get -format=json secret/myapp

# Read specific version
vault kv get -version=2 secret/myapp

# List
vault kv list secret/

# Delete (soft)
vault kv delete secret/myapp

# Undelete
vault kv undelete -versions=1 secret/myapp

# Destroy (permanent)
vault kv destroy -versions=1,2,3 secret/myapp
```

### Metadata

```bash
# Get metadata
vault kv metadata get secret/myapp

# Set max versions
vault kv metadata put -max-versions=5 secret/myapp

# Delete all versions and metadata
vault kv metadata delete secret/myapp
```

---

## Database Secrets Engine

### Enable & Configure

```bash
# Enable
vault secrets enable database

# Configure PostgreSQL
vault write database/config/mydb \
    plugin_name=postgresql-database-plugin \
    connection_url="postgresql://{{username}}:{{password}}@db.example.com:5432/mydb" \
    allowed_roles="readonly,readwrite" \
    username="vault" \
    password="vaultpass"

# Rotate root credentials
vault write -f database/rotate-root/mydb
```

### Roles

```bash
# Create readonly role
vault write database/roles/readonly \
    db_name=mydb \
    creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
    default_ttl=1h \
    max_ttl=24h

# Create readwrite role
vault write database/roles/readwrite \
    db_name=mydb \
    creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT ALL ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
    default_ttl=1h \
    max_ttl=24h
```

### Generate Credentials

```bash
# Get dynamic credentials
vault read database/creds/readonly

# Output:
# lease_id       database/creds/readonly/xxxxx
# lease_duration 1h
# username       v-token-readonly-xxxxx
# password       A1b2C3d4E5f6G7h8
```

---

## Transit Secrets Engine

### Enable & Create Keys

```bash
# Enable
vault secrets enable transit

# Create key
vault write -f transit/keys/mykey

# Create key with specific type
vault write -f transit/keys/mykey type=aes256-gcm96

# List keys
vault list transit/keys
```

### Encrypt & Decrypt

```bash
# Encrypt (plaintext must be base64)
vault write transit/encrypt/mykey \
    plaintext=$(echo -n "secret data" | base64)

# Decrypt
vault write transit/decrypt/mykey \
    ciphertext="vault:v1:xxxxx"

# Decrypt and decode
vault write -field=plaintext transit/decrypt/mykey \
    ciphertext="vault:v1:xxxxx" | base64 -d
```

### Key Rotation

```bash
# Rotate key
vault write -f transit/keys/mykey/rotate

# Rewrap ciphertext with latest key
vault write transit/rewrap/mykey \
    ciphertext="vault:v1:xxxxx"

# Set minimum decryption version
vault write transit/keys/mykey/config \
    min_decryption_version=2
```

---

## PKI Secrets Engine

### Enable & Configure

```bash
# Enable
vault secrets enable pki

# Set max TTL
vault secrets tune -max-lease-ttl=87600h pki

# Generate root CA
vault write pki/root/generate/internal \
    common_name="Example Root CA" \
    ttl=87600h
```

### Intermediate CA

```bash
# Enable intermediate
vault secrets enable -path=pki_int pki

# Generate CSR
vault write pki_int/intermediate/generate/internal \
    common_name="Example Intermediate CA" \
    | jq -r '.data.csr' > intermediate.csr

# Sign with root
vault write pki/root/sign-intermediate \
    csr=@intermediate.csr \
    format=pem_bundle \
    ttl=43800h \
    | jq -r '.data.certificate' > intermediate.crt

# Set signed certificate
vault write pki_int/intermediate/set-signed \
    certificate=@intermediate.crt
```

### Roles & Certificates

```bash
# Create role
vault write pki_int/roles/example-dot-com \
    allowed_domains="example.com" \
    allow_subdomains=true \
    max_ttl=72h

# Issue certificate
vault write pki_int/issue/example-dot-com \
    common_name="app.example.com" \
    ttl=24h
```

---

## Policies

### Write Policy

```bash
# From file
vault policy write myapp policy.hcl

# Inline
vault policy write myapp - <<EOF
path "secret/data/myapp/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}
EOF
```

### Policy Templates

```hcl
# Read-only
path "secret/data/myapp/*" {
  capabilities = ["read", "list"]
}

# Full access
path "secret/data/myapp/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Admin (with sudo)
path "secret/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Deny specific path
path "secret/data/myapp/admin/*" {
  capabilities = ["deny"]
}

# Templated policy (uses token metadata)
path "secret/data/{{identity.entity.name}}/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}
```

---

## Tokens

### Create

```bash
# Basic
vault token create

# With options
vault token create \
    -policy=myapp \
    -ttl=1h \
    -max-ttl=4h \
    -display-name="myapp-token"

# Orphan (no parent)
vault token create -orphan -policy=myapp

# Batch token (lightweight)
vault token create -type=batch -policy=myapp

# Periodic token (renewable indefinitely)
vault token create -period=1h -policy=myapp
```

### Manage

```bash
# Lookup self
vault token lookup

# Lookup other
vault token lookup <token>
vault token lookup -accessor <accessor>

# Renew
vault token renew
vault token renew -increment=30m

# Revoke
vault token revoke <token>
vault token revoke -self
vault token revoke -accessor <accessor>

# Check capabilities
vault token capabilities <token> secret/data/myapp
```

---

## Leases

```bash
# List leases (prefix)
vault list sys/leases/lookup/database/creds/readonly

# Renew
vault lease renew <lease_id>
vault lease renew -increment=1h <lease_id>

# Revoke
vault lease revoke <lease_id>

# Revoke all under prefix
vault lease revoke -prefix database/creds/readonly

# Force revoke (skip cleanup)
vault lease revoke -force <lease_id>
```

---

## Operator Commands

### Initialization

```bash
# Initialize (default 5 shares, 3 threshold)
vault operator init

# Custom shares
vault operator init -key-shares=3 -key-threshold=2

# PGP encryption
vault operator init -pgp-keys="keybase:user1,keybase:user2,..."
```

### Seal/Unseal

```bash
# Unseal (repeat for each key share)
vault operator unseal <key>

# Seal (emergency only!)
vault operator seal

# Check seal status
vault status
```

### Raft Operations

```bash
# List peers
vault operator raft list-peers

# Join cluster
vault operator raft join <leader_addr>

# Remove peer
vault operator raft remove-peer <node_id>

# Snapshot
vault operator raft snapshot save backup.snap
vault operator raft snapshot restore backup.snap
```

---

## Audit

```bash
# Enable file audit
vault audit enable file file_path=/var/log/vault/audit.log

# Enable syslog
vault audit enable syslog tag="vault"

# List audit devices
vault audit list

# Disable
vault audit disable file/
```

---

## Troubleshooting

```bash
# Check server status
vault status

# Debug mode (verbose)
VAULT_LOG_LEVEL=debug vault <command>

# Check path permissions
vault token capabilities <token> <path>

# Read raw API response
vault read -output-curl-string secret/data/myapp

# Test auth
vault login -method=<method> -no-store <credentials>

# List leases for debugging
vault list sys/leases/lookup/
```

---

*From "Vault CLI Mastery" - [vaultmastery.org](https://vaultmastery.org)*
