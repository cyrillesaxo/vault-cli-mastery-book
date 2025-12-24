# AppRole Authentication Examples

AppRole is designed for machine-to-machine authentication. It uses a **Role ID** (like a username) and **Secret ID** (like a password) to generate tokens.

## Quick Setup

```bash
# Enable AppRole
vault auth enable approle
```

## Create a Role

```bash
# Basic role
vault write auth/approle/role/myapp \
    token_ttl=1h \
    token_max_ttl=4h \
    policies="myapp"

# Production role with constraints
vault write auth/approle/role/myapp \
    token_ttl=1h \
    token_max_ttl=4h \
    token_policies="myapp" \
    secret_id_ttl=10m \
    secret_id_num_uses=1 \
    bind_secret_id=true
```

## Role Configuration Options

| Parameter | Description | Recommended |
|-----------|-------------|-------------|
| `token_ttl` | Initial token TTL | 1h |
| `token_max_ttl` | Maximum token lifetime | 4h |
| `token_policies` | Policies to attach | Least privilege |
| `secret_id_ttl` | Secret ID lifetime | 10m |
| `secret_id_num_uses` | Uses before expiry | 1 |
| `bind_secret_id` | Require secret ID | true |

## Get Credentials

```bash
# Get Role ID (can be shared/stored)
vault read auth/approle/role/myapp/role-id
# role_id    db02de05-fa39-4855-059b-67221c5c2f63

# Generate Secret ID (keep secure!)
vault write -f auth/approle/role/myapp/secret-id
# secret_id             6a174c20-f6de-a53c-74d2-6018fcceff64
# secret_id_accessor    c454f7e5-996e-7230-6074-6ef26b7bcf86
```

## Login

```bash
# Login with role_id and secret_id
vault write auth/approle/login \
    role_id="db02de05-fa39-4855-059b-67221c5c2f63" \
    secret_id="6a174c20-f6de-a53c-74d2-6018fcceff64"

# Output:
# token               s.ncEw5bAZJqvGJgl8VBBIBpSE
# token_accessor      t6Kza7yz2BGQZ9fnV3lOJqjE
# token_duration      1h
# token_policies      ["default" "myapp"]
```

## Complete Script

```bash
#!/bin/bash
# approle-login.sh - Login using AppRole

set -euo pipefail

ROLE_ID=${VAULT_ROLE_ID:-}
SECRET_ID=${VAULT_SECRET_ID:-}

if [ -z "$ROLE_ID" ] || [ -z "$SECRET_ID" ]; then
    echo "ERROR: Set VAULT_ROLE_ID and VAULT_SECRET_ID"
    exit 1
fi

# Login and extract token
TOKEN=$(vault write -format=json auth/approle/login \
    role_id="$ROLE_ID" \
    secret_id="$SECRET_ID" \
    | jq -r '.auth.client_token')

export VAULT_TOKEN="$TOKEN"
echo "Logged in successfully"

# Verify
vault token lookup
```

## Push vs Pull Secret ID

### Pull Mode (Default)
Application requests its own Secret ID.

```bash
# App requests Secret ID (requires permission)
vault write -f auth/approle/role/myapp/secret-id
```

### Push Mode
Trusted orchestrator provides Secret ID to app.

```bash
# Orchestrator generates Secret ID
SECRET_ID=$(vault write -f -format=json auth/approle/role/myapp/secret-id \
    | jq -r '.data.secret_id')

# Push to application securely (env var, file, etc.)
docker run -e VAULT_SECRET_ID="$SECRET_ID" myapp
```

## Best Practices

1. **Short Secret ID TTL** - 10 minutes or less
2. **Single-use Secret IDs** - `secret_id_num_uses=1`
3. **Short Token TTL** - 1 hour, renew as needed
4. **Least privilege policies** - Only what the app needs
5. **Store Role ID in config** - It's not sensitive
6. **Never store Secret ID** - Use at runtime only

## Troubleshooting

```bash
# Check role exists
vault read auth/approle/role/myapp

# List roles
vault list auth/approle/role

# Check Secret ID status
vault write auth/approle/role/myapp/secret-id-accessor/lookup \
    secret_id_accessor="c454f7e5-996e-7230-6074-6ef26b7bcf86"

# Destroy Secret ID (if compromised)
vault write auth/approle/role/myapp/secret-id-accessor/destroy \
    secret_id_accessor="c454f7e5-996e-7230-6074-6ef26b7bcf86"
```

## Security Considerations

| Threat | Mitigation |
|--------|------------|
| Stolen Role ID | Useless without Secret ID |
| Stolen Secret ID | Short TTL + single use |
| Stolen both | Token TTL limits damage |
| Compromised app | Revoke token immediately |

## See Also

- [Kubernetes Auth](kubernetes.md)
- [Policy Examples](../../policies/)
