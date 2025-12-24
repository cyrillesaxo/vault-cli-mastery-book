# E.A.T. Framework Quick Reference

> *The grammar of every Vault command*

## The Pattern

```
vault <ENGINE> <ACTION> <TARGET> [OPTIONS]
```

| Component | Question | Examples |
|-----------|----------|----------|
| **E**ngine | What domain? | `secrets`, `auth`, `token`, `lease`, `operator` |
| **A**ction | What operation? | `enable`, `disable`, `read`, `write`, `delete`, `list` |
| **T**arget | Which resource? | `secret/data/myapp`, `auth/approle/role/web` |

---

## Engine Domains

| Engine | Purpose | Common Actions |
|--------|---------|----------------|
| `secrets` | Manage secrets engines | `enable`, `disable`, `list`, `tune` |
| `auth` | Manage auth methods | `enable`, `disable`, `list`, `tune` |
| `token` | Token operations | `create`, `lookup`, `renew`, `revoke` |
| `lease` | Lease operations | `renew`, `revoke` |
| `operator` | Cluster operations | `init`, `unseal`, `seal`, `raft` |
| `policy` | Policy management | `write`, `read`, `list`, `delete` |
| `kv` | KV secrets (shorthand) | `put`, `get`, `delete`, `list` |

---

## Action Verbs

### Data Flow Direction

| Action | Direction | Effect |
|--------|-----------|--------|
| `read` / `get` | Vault → You | Retrieve data |
| `write` / `put` | You → Vault | Store/modify data |
| `delete` | You → Vault | Remove data |
| `list` | Vault → You | Enumerate paths |

### Lifecycle Actions

| Action | Effect |
|--------|--------|
| `enable` | Activate engine/method at path |
| `disable` | Deactivate and remove all data |
| `tune` | Modify configuration |
| `create` | Generate new resource |
| `renew` | Extend TTL |
| `revoke` | Terminate immediately |

---

## Command Patterns by Task

### Secrets Engines

```bash
# Enable
vault secrets enable [-path=PATH] TYPE
vault secrets enable -path=prod pki

# Disable (WARNING: destroys all data)
vault secrets disable PATH/
vault secrets disable prod/

# List enabled
vault secrets list

# Tune settings
vault secrets tune -default-lease-ttl=1h PATH/
```

### Authentication Methods

```bash
# Enable
vault auth enable [-path=PATH] TYPE
vault auth enable -path=corp ldap

# Disable
vault auth disable PATH/

# List enabled
vault auth list

# Login
vault login -method=TYPE [OPTIONS]
vault login -method=userpass username=admin
```

### KV Secrets (v2)

```bash
# Write
vault kv put PATH key=value
vault kv put secret/myapp password=s3cr3t

# Read
vault kv get PATH
vault kv get -version=2 secret/myapp

# Delete (soft delete)
vault kv delete PATH

# Undelete
vault kv undelete -versions=1 PATH

# Destroy (permanent)
vault kv destroy -versions=1 PATH

# List
vault kv list PATH
```

### Tokens

```bash
# Create
vault token create [-policy=POLICY] [-ttl=DURATION]

# Lookup self
vault token lookup

# Lookup specific
vault token lookup TOKEN

# Renew
vault token renew [TOKEN]

# Revoke
vault token revoke TOKEN
vault token revoke -self
vault token revoke -accessor ACCESSOR
```

### Leases

```bash
# Renew
vault lease renew LEASE_ID
vault lease renew -increment=1h LEASE_ID

# Revoke
vault lease revoke LEASE_ID
vault lease revoke -prefix PATH/

# Force revoke (no cleanup)
vault lease revoke -force LEASE_ID
```

### Policies

```bash
# Write
vault policy write NAME FILE.hcl
vault policy write myapp policy.hcl

# Read
vault policy read NAME

# List
vault policy list

# Delete
vault policy delete NAME
```

---

## Path Patterns

### KV v2 Path Structure

```
secret/                    # Mount point
├── data/                  # Actual secret data
│   └── myapp/
│       └── config         # vault kv get secret/myapp/config
├── metadata/              # Version info
│   └── myapp/
│       └── config         # vault kv metadata get secret/myapp/config
└── delete/                # Soft delete endpoint
    └── myapp/
        └── config
```

### Auth Method Paths

```
auth/
├── approle/
│   ├── role/
│   │   └── myapp/
│   │       ├── role-id    # GET for role ID
│   │       └── secret-id  # POST to generate
│   └── login              # POST to authenticate
├── userpass/
│   └── users/
│       └── admin          # User configuration
└── token/
    ├── create             # Create tokens
    ├── lookup             # Inspect tokens
    └── revoke             # Revoke tokens
```

---

## Common Option Flags

| Flag | Purpose | Example |
|------|---------|---------|
| `-path=` | Custom mount path | `-path=prod` |
| `-format=` | Output format | `-format=json` |
| `-field=` | Extract single field | `-field=data` |
| `-ttl=` | Time-to-live | `-ttl=1h` |
| `-policy=` | Attach policy | `-policy=myapp` |
| `-force` | Skip confirmations | `-force` |
| `-f` | Force write (no data) | `-f` |

---

## E.A.T. Parsing Exercise

Parse these commands:

```bash
vault secrets enable -path=payments transit
# Engine: secrets
# Action: enable
# Target: payments (path) + transit (type)

vault kv put secret/api key=abc123
# Engine: kv
# Action: put
# Target: secret/api

vault token revoke -accessor abcd1234
# Engine: token
# Action: revoke
# Target: accessor abcd1234

vault lease renew -increment=30m database/creds/readonly/xyz
# Engine: lease
# Action: renew
# Target: database/creds/readonly/xyz
```

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────────┐
│                    E.A.T. FRAMEWORK                         │
├─────────────────────────────────────────────────────────────┤
│  vault <ENGINE> <ACTION> <TARGET>                           │
├─────────────────────────────────────────────────────────────┤
│  ENGINES        ACTIONS           TARGETS                   │
│  ───────        ───────           ───────                   │
│  secrets        enable/disable    path + type               │
│  auth           read/write        specific resource         │
│  token          list/delete       path patterns             │
│  lease          create/renew                                │
│  policy         revoke                                      │
│  kv             put/get                                     │
│  operator       tune                                        │
├─────────────────────────────────────────────────────────────┤
│  Remember: The command tells you what it does!              │
│  vault secrets enable = enable a secrets engine             │
│  vault token revoke   = revoke a token                      │
└─────────────────────────────────────────────────────────────┘
```

---

*From "Vault CLI Mastery" - [vaultmastery.org](https://vaultmastery.org)*
