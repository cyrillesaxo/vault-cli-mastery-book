# Vault CLI Mastery

[![HashiCorp Vault](https://img.shields.io/badge/HashiCorp-Vault-000000?style=flat&logo=vault&logoColor=white)](https://www.vaultproject.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Certification](https://img.shields.io/badge/Exam%20Prep-Vault%20Associate-blue)](https://www.hashicorp.com/certification/vault-associate)

**The Theory-First Approach to HashiCorp Vault**

> *"Understand ONE framework, derive ANY command."*

This repository contains code examples, policy templates, and practice labs from the book **Vault CLI Mastery: The Definitive Guide to HashiCorp Vault Operations**.

📖 **Get the Book:** [vaultmastery.org](https://vaultmastery.org)  
🎮 **Practice Labs:** [vaultcligames.com](https://vaultcligames.com)

---

## 🎯 What Makes This Different

Most Vault resources teach commands. This book teaches a **thinking system**.

### The E.A.T. Framework

Every Vault command follows a predictable grammar:

```
vault <ENGINE> <ACTION> <TARGET>
```

| Component | What It Means | Examples |
|-----------|---------------|----------|
| **Engine** | Domain of authority | `secrets`, `auth`, `token`, `lease` |
| **Action** | Direction of data flow | `enable`, `write`, `read`, `delete` |
| **Target** | Specific resource path | `secret/data/app`, `auth/approle/role/myapp` |

**Example Breakdown:**
```bash
vault secrets enable -path=prod pki
#     ^^^^^^^ ^^^^^^ ^^^^^^^^^^^^ ^^^
#     ENGINE  ACTION TARGET       TYPE
```

---

## 🏗️ System Architecture

Vault operates as a **three-layer system**. Every operation flows through all three layers.

```
┌─────────────────────────────────────────────────────────────────┐
│                      CLIENT REQUEST                              │
│                 (vault kv get secret/myapp)                      │
└─────────────────────────────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                    LAYER 1: HTTP API                      │  │
│  │  • Receives REST requests                                 │  │
│  │  • Routes to appropriate handler                          │  │
│  └───────────────────────────────────────────────────────────┘  │
│                               │                                  │
│                               ▼                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                 LAYER 2: SECURITY BARRIER                 │  │
│  │  • Authentication (WHO are you?)                          │  │
│  │  • Authorization (WHAT can you do?)                       │  │
│  │  • Encryption/Decryption (master key in memory)           │  │
│  └───────────────────────────────────────────────────────────┘  │
│                               │                                  │
│                               ▼                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                 LAYER 3: STORAGE BACKEND                  │  │
│  │  • Persistent storage (encrypted at rest)                 │  │
│  │  • Raft (integrated) or Consul                            │  │
│  │  • NEVER sees plaintext                                   │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
│                           VAULT SERVER                           │
└─────────────────────────────────────────────────────────────────┘
```

**Key Insight:** The Security Barrier is where the magic happens. When Vault is sealed, the barrier is locked. When unsealed, data flows through it for encryption/decryption.

---

## 🔄 The Five Categories & Their Relationships

Vault organizes functionality into five interconnected domains:

```
                        ┌─────────────┐
                        │    AUTH     │
                        │  (Prove ID) │
                        └──────┬──────┘
                               │ creates
                               ▼
                        ┌─────────────┐
                        │   TOKENS    │◄──────┐
                        │  (Identity) │       │
                        └──────┬──────┘       │
                               │ have         │ (dynamic secrets
                               ▼              │  create leases)
                        ┌─────────────┐       │
                        │  POLICIES   │       │
                        │  (Permit)   │       │
                        └──────┬──────┘       │
                               │ allow        │
                               ▼              │
                        ┌─────────────┐       │
                        │   SECRETS   │───────┤
                        │  (Data)     │       │
                        └──────┬──────┘       │
                               │ produce      │
                               ▼              │
                        ┌─────────────┐       │
                        │   LEASES    │───────┘
                        │  (Time)     │ expire/revoke
                        └─────────────┘
```

### Category → E.A.T. Engine Mapping

| Category | Question Answered | CLI Engine | Example Command |
|----------|-------------------|------------|-----------------|
| **Auth** | WHO are you? | `vault auth` | `vault auth enable approle` |
| **Tokens** | WHAT identity? | `vault token` | `vault token create -policy=myapp` |
| **Policies** | WHAT can you do? | `vault policy` | `vault policy write myapp policy.hcl` |
| **Secrets** | WHERE is data? | `vault secrets`, `vault kv` | `vault kv get secret/myapp` |
| **Leases** | HOW LONG? | `vault lease` | `vault lease renew <lease_id>` |

### Workflow: From Authentication to Secret Access

```
Step 1: AUTHENTICATE          Step 2: TOKEN ISSUED         Step 3: POLICY CHECK
──────────────────────        ────────────────────         ──────────────────────
┌──────────────────┐          ┌──────────────────┐         ┌──────────────────┐
│ vault login      │   ───►   │ Token created    │   ───►  │ Token has        │
│ -method=approle  │          │ with policies    │         │ policy "myapp"   │
│ role_id=x        │          │ ["myapp"]        │         │ attached         │
│ secret_id=y      │          │                  │         │                  │
└──────────────────┘          └──────────────────┘         └──────────────────┘

Step 4: ACCESS SECRET         Step 5: LEASE CREATED        Step 6: CLEANUP
─────────────────────         ────────────────────         ────────────────
┌──────────────────┐          ┌──────────────────┐         ┌──────────────────┐
│ vault read       │   ───►   │ Lease tracks     │   ───►  │ Lease expires    │
│ database/creds/  │          │ credential with  │         │ Vault revokes    │
│ readonly         │          │ TTL and ID       │         │ DB credentials   │
└──────────────────┘          └──────────────────┘         └──────────────────┘
```

---

## 📊 Data Transformation Patterns

### Pattern 1: Static Secrets (KV Engine)

```
WRITE:  {"password": "s3cr3t"}  ───►  [Barrier Encrypts]  ───►  Encrypted blob
READ:   Encrypted blob          ───►  [Barrier Decrypts]  ───►  {"password": "s3cr3t"}
```

### Pattern 2: Dynamic Secrets (Database Engine)

```
REQUEST:  Client asks for credentials
          ───►  Vault generates username/password
          ───►  Vault runs CREATE ROLE on database
          ───►  Client receives credentials + lease_id

EXPIRY:   Lease expires or revoked
          ───►  Vault runs DROP ROLE on database
          ───►  Credentials no longer valid
```

### Pattern 3: Transit Encryption

```
ENCRYPT:  "secret data" (base64)  ───►  "vault:v1:ciphertext..."
DECRYPT:  "vault:v1:ciphertext"   ───►  "secret data" (base64)
ROTATE:   New key version created, old ciphertext still decryptable
REWRAP:   "vault:v1:old..."       ───►  "vault:v2:new..."
```

[View Complete Architecture Guide →](docs/architecture.md)

### The Seven Invariants

Universal truths that govern ALL Vault behavior:

1. **Everything Dies** — Tokens, leases, secrets all expire or get revoked
2. **Time Decays All** — TTLs are fundamental; nothing is permanent
3. **Some Actions Are Irreversible** — Key deletion, seal operations cannot be undone
4. **Silence Equals Defaults** — Unspecified values get system defaults
5. **Hierarchy Determines Outcome** — Specific policies override general ones
6. **Capability Is State Transition** — Every operation changes system state
7. **Everything Is Recorded** — Audit logs capture all API operations

---

## 📁 Repository Structure

```
vault-cli-mastery-book/
├── cheatsheets/               # Quick reference guides
│   ├── eat-framework.md       # E.A.T. grammar reference
│   ├── seven-invariants.md    # Universal truths
│   ├── category-relationships.md  # How categories connect
│   └── cli-commands.md        # Copy-paste commands
├── docs/                      # Deep-dive documentation
│   ├── architecture.md        # Complete system architecture
│   └── certification-prep.md  # Exam study guide
├── examples/                  # Working code examples
│   ├── auth/                  # Authentication methods
│   ├── secrets-engines/       # KV, PKI, Database, Transit
│   ├── policies/              # HCL policy templates
│   └── transit/               # Encryption as a service
├── scenarios/                 # Real-world scenarios
│   ├── incidents/             # Production incidents & postmortems
│   ├── troubleshooting/       # Debug guides
│   ├── migrations/            # Migration playbooks
│   └── production-patterns/   # Best practices
├── labs/                      # Hands-on exercises
└── scripts/                   # Automation scripts
```

---

## 🚀 Quick Start

### Prerequisites

- HashiCorp Vault 1.15+ ([Install Guide](https://developer.hashicorp.com/vault/docs/install))
- Bash or Zsh shell
- `jq` for JSON parsing

### Start a Dev Server

```bash
# Start Vault in dev mode (DO NOT USE IN PRODUCTION)
vault server -dev -dev-root-token-id="root"

# In another terminal
export VAULT_ADDR='http://127.0.0.1:8200'
export VAULT_TOKEN='root'

# Verify
vault status
```

### Run Your First E.A.T. Command

```bash
# Enable KV secrets engine
vault secrets enable -path=demo kv-v2
#     ^^^^^^^ ^^^^^^ ^^^^^^^^^^^ ^^^^^
#     ENGINE  ACTION TARGET      TYPE

# Write a secret
vault kv put demo/myapp password="s3cr3t"
#     ^^ ^^^ ^^^^^^^^^^^ ^^^^^^^^^^^^^^^^
#     ENGINE ACT TARGET   DATA

# Read it back
vault kv get demo/myapp
```

---

## 📚 Book Chapters → Code Examples

| Chapter | Topic | Code Location |
|---------|-------|---------------|
| Ch. 9 | E.A.T. Framework | [`cheatsheets/eat-framework.md`](cheatsheets/eat-framework.md) |
| Ch. 13-19 | Seven Invariants | [`cheatsheets/seven-invariants.md`](cheatsheets/seven-invariants.md) |
| Ch. 20 | Auth Methods | [`examples/auth/`](examples/auth/) |
| Ch. 21 | Policies | [`examples/policies/`](examples/policies/) |
| Ch. 22 | KV Secrets | [`examples/secrets-engines/kv/`](examples/secrets-engines/kv/) |
| Ch. 24 | Database Engine | [`examples/secrets-engines/database/`](examples/secrets-engines/database/) |
| Ch. 26 | Transit Engine | [`examples/transit/`](examples/transit/) |
| Ch. 39 | Token Management | [`examples/tokens/`](examples/tokens/) |
| Appendix F | Emergency Runbooks | [`scripts/emergency/`](scripts/emergency/) |
| Appendix K | Cert Prep | [`docs/certification-prep.md`](docs/certification-prep.md) |

---

## 🚨 Real-World Scenarios

Learn from production experience before it happens to you.

### Incidents & Postmortems

| Incident | Impact | Lesson |
|----------|--------|--------|
| [Roblox Outage](scenarios/incidents/real-world-incidents.md#incident-1-the-roblox-outage-october-2021) | 73-hour outage | Use Integrated Storage over Consul |
| [Leaked Root Token](scenarios/incidents/real-world-incidents.md#incident-2-the-leaked-root-token) | Full compromise | Never use root token in production |
| [Certificate Expiry](scenarios/incidents/real-world-incidents.md#incident-3-the-certificate-expiry-cascade) | $2.1M lost | Monitor PKI certificate TTLs |
| [Token Explosion](scenarios/incidents/real-world-incidents.md#incident-4-the-orphan-token-explosion) | 30-min latency | Avoid orphan tokens |
| [Disable Disaster](scenarios/incidents/real-world-incidents.md#incident-5-the-secrets-engine-disable-disaster) | 18-hour recovery | Confirm before destructive ops |
| [Lease Bomb](scenarios/incidents/real-world-incidents.md#incident-6-the-lease-bomb) | DB pool exhausted | Implement backoff logic |

### Troubleshooting Guides

- [Permission Denied (but policy looks correct)](scenarios/troubleshooting/production-troubleshooting.md#scenario-1-permission-denied-but-policy-looks-correct)
- [Vault Is Responding Slowly](scenarios/troubleshooting/production-troubleshooting.md#scenario-2-vault-is-responding-slowly)
- [Can't Renew Database Credentials](scenarios/troubleshooting/production-troubleshooting.md#scenario-3-application-cant-renew-database-credentials)
- [Vault Won't Unseal](scenarios/troubleshooting/production-troubleshooting.md#scenario-4-vault-wont-unseal-after-restart)

### Migration Playbooks

- [Consul → Integrated Raft Storage](scenarios/migrations/migration-scenarios.md#migration-1-consul-storage-to-integrated-raft-storage)
- [Shamir → Auto-Unseal (AWS KMS)](scenarios/migrations/migration-scenarios.md#migration-2-shamir-unseal-to-auto-unseal-aws-kms)
- [Single Node → HA Cluster](scenarios/migrations/migration-scenarios.md#migration-3-single-node-to-ha-cluster)
- [KV v1 → KV v2](scenarios/migrations/migration-scenarios.md#migration-4-kv-v1-to-kv-v2)

### Production Patterns

| Pattern | Do ✅ | Don't ❌ |
|---------|-------|---------|
| Auth | AppRole with short-lived Secret IDs | Long-lived tokens |
| Secrets | Dynamic database credentials | Static passwords in KV |
| Policies | Least privilege, templated | `path "*"` with sudo |
| Operations | Automated backups + audit | "We'll do it later" |

[View All Patterns →](scenarios/production-patterns/patterns-and-antipatterns.md)

---

## 🎓 Certification Prep

This book covers **100% of Vault Associate exam objectives**:

| Domain | Weight | Coverage |
|--------|--------|----------|
| Authentication Methods | 15% | ✅ Chapter 20 |
| Vault Policies | 15% | ✅ Chapter 21 |
| Vault Tokens | 10% | ✅ Chapter 39 |
| Secrets Engines | 20% | ✅ Chapters 22-26 |
| Vault Architecture | 10% | ✅ Chapter 8 |
| Encryption as a Service | 10% | ✅ Chapter 26 |
| Vault Leases | 10% | ✅ Chapter 14 |
| Vault CLI | 10% | ✅ Chapter 9 |

**Time to certification:**
- New to Vault: 4-6 weeks
- Some experience: 2-3 weeks
- Daily Vault users: 1-2 weeks

---

## 🛠️ Examples

### Authentication: AppRole

```bash
# Enable AppRole auth
vault auth enable approle

# Create a role
vault write auth/approle/role/myapp \
    token_ttl=1h \
    token_max_ttl=4h \
    secret_id_ttl=10m \
    policies="myapp-policy"

# Get role ID (public)
vault read auth/approle/role/myapp/role-id

# Generate secret ID (private)
vault write -f auth/approle/role/myapp/secret-id

# Login
vault write auth/approle/login \
    role_id="<role-id>" \
    secret_id="<secret-id>"
```

### Policies: Least Privilege

```hcl
# examples/policies/app-readonly.hcl
path "secret/data/myapp/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/myapp/*" {
  capabilities = ["list"]
}

# Explicitly deny admin paths
path "secret/data/myapp/admin/*" {
  capabilities = ["deny"]
}
```

### Transit: Encryption as a Service

```bash
# Enable transit engine
vault secrets enable transit

# Create an encryption key
vault write -f transit/keys/my-key

# Encrypt data (must be base64 encoded)
vault write transit/encrypt/my-key \
    plaintext=$(echo "secret data" | base64)

# Decrypt data
vault write transit/decrypt/my-key \
    ciphertext="vault:v1:..."

# Rotate key (old data still decryptable)
vault write -f transit/keys/my-key/rotate
```

---

## 🔧 Useful Scripts

### Check Token TTL
```bash
#!/bin/bash
# scripts/check-token-ttl.sh
TOKEN_INFO=$(vault token lookup -format=json)
TTL=$(echo $TOKEN_INFO | jq -r '.data.ttl')
EXPIRE=$(echo $TOKEN_INFO | jq -r '.data.expire_time')

echo "Current token TTL: ${TTL}s"
echo "Expires at: $EXPIRE"

if [ "$TTL" -lt 300 ]; then
    echo "⚠️  WARNING: Token expires in less than 5 minutes!"
fi
```

### Emergency Seal
```bash
#!/bin/bash
# scripts/emergency/seal-vault.sh
# USE ONLY IN EMERGENCIES

echo "⚠️  WARNING: This will seal Vault and stop all operations!"
read -p "Type 'SEAL' to confirm: " confirm

if [ "$confirm" = "SEAL" ]; then
    vault operator seal
    echo "Vault has been sealed. Unseal keys required to resume."
else
    echo "Aborted."
fi
```

---

## 📖 Additional Resources

- 📘 **Full Book:** [vaultmastery.org](https://vaultmastery.org)
- 🎮 **Interactive Labs:** [vaultcligames.com](https://vaultcligames.com)
- 📚 **Official Docs:** [developer.hashicorp.com/vault](https://developer.hashicorp.com/vault)
- 🎓 **Certification:** [hashicorp.com/certification/vault-associate](https://www.hashicorp.com/certification/vault-associate)

---

## 🤝 Contributing

Found an error? Have a better example? Contributions welcome!

1. Fork this repository
2. Create a feature branch (`git checkout -b fix/policy-example`)
3. Commit your changes (`git commit -m 'Fix policy path glob'`)
4. Push to the branch (`git push origin fix/policy-example`)
5. Open a Pull Request

---

## 📄 License

Code examples in this repository are licensed under the MIT License. See [LICENSE](LICENSE) for details.

The book content itself is copyrighted. Please purchase the book to support continued development.

---

## 👤 Author

**Cyrille Eloundou**  
Senior Java Solution Architect | HashiCorp Vault Enterprise Specialist

- 🌐 [vaultmastery.org](https://vaultmastery.org)
- 📧 Contact via website

---

*"Theory builds understanding. Practice builds mastery."*
