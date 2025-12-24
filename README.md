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
├── cheatsheets/           # Quick reference guides
│   ├── eat-framework.md   # E.A.T. grammar reference
│   ├── seven-invariants.md
│   └── cli-commands.md
├── examples/              # Working code examples
│   ├── auth/              # Authentication methods
│   ├── secrets-engines/   # KV, PKI, Database, Transit
│   ├── policies/          # HCL policy templates
│   ├── tokens/            # Token management
│   ├── leases/            # Lease operations
│   ├── transit/           # Encryption as a service
│   └── troubleshooting/   # Debug scripts
├── labs/                  # Hands-on exercises
├── scripts/               # Automation scripts
├── diagrams/              # Architecture diagrams
└── docs/                  # Additional documentation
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
