# The Seven Invariants of Vault

> *Universal truths that govern ALL Vault behavior*

These invariants are not features—they're fundamental properties. Understanding them lets you predict Vault's behavior in ANY situation.

---

## Invariant 1: Everything Dies

**Statement:** Every token, lease, and secret has a finite lifespan.

### Implications

- Tokens expire at their TTL
- Leases expire and revoke credentials
- Parent token death = child token death
- No permanent access exists

### Code Examples

```bash
# Token with explicit TTL
vault token create -ttl=1h -policy=myapp

# Check remaining TTL
vault token lookup -format=json | jq '.data.ttl'

# Revoke cascades to children
vault token revoke <parent-token>
# All child tokens also revoked
```

### Mental Model

```
Parent Token (1h TTL)
├── Child Token 1 (30m TTL) ─── Dies when parent dies OR at 30m
├── Child Token 2 (2h TTL)  ─── Dies when parent dies (capped at 1h)
└── Child Token 3 (orphan)  ─── Survives parent death
```

### Exam Questions This Answers

- "What happens when a parent token is revoked?"
- "Can a child token outlive its parent?"
- "What is the maximum lifetime of a token?"

---

## Invariant 2: Time Decays All

**Statement:** TTLs are fundamental; nothing is permanent by design.

### Key Concepts

| Term | Definition |
|------|------------|
| **TTL** | Initial time-to-live |
| **max_TTL** | Absolute maximum lifetime |
| **explicit_max_TTL** | Override for specific tokens |
| **period** | For periodic tokens (no max_TTL) |

### The TTL Hierarchy

```
System max_TTL (default: 32 days)
    └── Mount max_TTL
        └── Role max_TTL
            └── Token max_TTL
                └── Request TTL
```

### Code Examples

```bash
# Set mount-level defaults
vault secrets tune -default-lease-ttl=1h -max-lease-ttl=24h secret/

# Create token with TTL
vault token create -ttl=4h -explicit-max-ttl=8h

# Renew (cannot exceed max_TTL)
vault token renew -increment=2h <token>

# Check TTL boundaries
vault read sys/mounts/secret/tune
```

### Exam Questions This Answers

- "What is the difference between TTL and max_TTL?"
- "Can a token be renewed indefinitely?"
- "What happens when max_TTL is reached?"

---

## Invariant 3: Some Actions Are Irreversible

**Statement:** Certain operations cannot be undone. Ever.

### Irreversible Actions

| Action | Consequence |
|--------|-------------|
| `vault operator seal` | All operations stop until unseal |
| `vault secrets disable PATH/` | All data at path destroyed |
| `vault kv destroy` | Permanent data deletion |
| Transit key deletion | Data encrypted with key unrecoverable |
| Root token revocation | Cannot be recreated without init |

### Code Examples

```bash
# DANGER: Destroys all data at mount
vault secrets disable secret/
# Cannot recover!

# DANGER: Permanent secret deletion
vault kv destroy -versions=1,2,3 secret/myapp
# Cannot recover!

# DANGER: Key deletion (requires soft delete first)
vault write transit/keys/mykey/config deletion_allowed=true
vault delete transit/keys/mykey
# All encrypted data unrecoverable!
```

### Protection Patterns

```bash
# Prevent accidental key deletion
vault write transit/keys/mykey/config deletion_allowed=false

# KV soft delete (recoverable)
vault kv delete secret/myapp           # Soft delete
vault kv undelete -versions=1 secret/myapp  # Recovery

# KV destroy (permanent)
vault kv destroy -versions=1 secret/myapp   # No recovery
```

### Exam Questions This Answers

- "Can you recover a deleted Transit key?"
- "What is the difference between delete and destroy in KV?"
- "What happens when you disable a secrets engine?"

---

## Invariant 4: Silence Equals Defaults

**Statement:** Unspecified parameters receive system defaults.

### Common Defaults

| Parameter | Default Value |
|-----------|---------------|
| TTL | 768h (32 days) |
| max_TTL | 768h (32 days) |
| Token type | service |
| KV version | v2 (recent Vault) |
| Seal type | Shamir |
| Key shares | 5 |
| Key threshold | 3 |

### Code Examples

```bash
# Implicit defaults
vault token create
# Uses: default TTL, default policies, service token

# Explicit values
vault token create \
    -ttl=1h \
    -max-ttl=4h \
    -policy=myapp \
    -type=batch

# Check what defaults you're getting
vault read sys/mounts/secret/tune
```

### Danger Zone

```bash
# These are NOT the same:
vault secrets enable kv           # KV v1 or v2? Depends on Vault version!
vault secrets enable -version=2 kv  # Explicitly v2
```

### Exam Questions This Answers

- "What is the default TTL for tokens?"
- "How many key shares are created by default?"
- "What token type is created if not specified?"

---

## Invariant 5: Hierarchy Determines Outcome

**Statement:** When multiple rules apply, specificity wins. Deny always wins.

### Policy Resolution

```
Most Specific Path Wins
Deny > Allow (always)
```

### Example Policy Conflict

```hcl
# Policy A
path "secret/data/*" {
  capabilities = ["read", "list"]
}

# Policy B
path "secret/data/admin/*" {
  capabilities = ["deny"]
}

# Result for secret/data/admin/config:
# Policy B wins (more specific) → DENIED
```

### Resolution Rules

1. Exact path beats glob path
2. More segments beat fewer segments
3. Deny beats any allow
4. First match in same specificity

### Code Examples

```bash
# Check effective permissions
vault token capabilities <token> secret/data/myapp

# Test path access
vault kv get secret/myapp  # See if policy allows
```

### Exam Questions This Answers

- "When two policies conflict, which wins?"
- "Does deny override allow?"
- "How does Vault resolve path globs?"

---

## Invariant 6: Capability Is State Transition

**Statement:** Every operation changes system state.

### State Machine View

```
                    ┌─────────────┐
       create       │             │      revoke
    ──────────────► │   ACTIVE    │ ◄──────────────
                    │             │
                    └──────┬──────┘
                           │
                     renew │ (extends TTL)
                           │
                    ┌──────▼──────┐
                    │   ACTIVE    │
                    │ (new TTL)   │
                    └─────────────┘
```

### Token States

| State | Description |
|-------|-------------|
| Created | New token, full TTL |
| Active | Valid, TTL counting down |
| Renewed | TTL extended (within max_TTL) |
| Expired | TTL reached zero |
| Revoked | Explicitly terminated |

### Lease States

```
Credential Request
        │
        ▼
    ISSUED (lease_id)
        │
        ├──► RENEWED (extended)
        │
        ├──► EXPIRED (auto-revoke)
        │
        └──► REVOKED (manual)
```

### Exam Questions This Answers

- "What states can a token be in?"
- "What happens when a lease expires?"
- "Can an expired token be renewed?"

---

## Invariant 7: Everything Is Recorded

**Statement:** All API operations are captured in audit logs.

### What Gets Logged

| Event Type | Details Captured |
|------------|------------------|
| Request | Path, method, client token (HMAC'd) |
| Response | Status, errors, warnings |
| Authentication | Method, success/failure |
| Authorization | Policy decisions |

### Audit Log Format

```json
{
  "type": "request",
  "time": "2024-01-15T10:30:00Z",
  "auth": {
    "token_type": "service",
    "policies": ["default", "myapp"]
  },
  "request": {
    "path": "secret/data/myapp",
    "operation": "read"
  },
  "response": {
    "data": {
      "keys": ["password"]  // Values HMAC'd, not plaintext
    }
  }
}
```

### Code Examples

```bash
# Enable file audit device
vault audit enable file file_path=/var/log/vault/audit.log

# Enable syslog
vault audit enable syslog

# List audit devices
vault audit list

# Check audit log (values are HMAC'd)
tail -f /var/log/vault/audit.log | jq
```

### Security Implications

- Audit logs contain HMAC'd values (not plaintext)
- Request path is visible (path design matters!)
- Failed auth attempts are logged
- Policy denials are logged

### Exam Questions This Answers

- "Are secret values stored in audit logs?"
- "What operations are captured in audit logs?"
- "Can audit logs be used for compliance?"

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────────┐
│                 THE SEVEN INVARIANTS                        │
├─────────────────────────────────────────────────────────────┤
│ 1. Everything Dies         Tokens/leases always expire      │
│ 2. Time Decays All         TTL is fundamental               │
│ 3. Some Actions Irreversible  Key deletion, disable, seal  │
│ 4. Silence = Defaults      Unspecified → system defaults    │
│ 5. Hierarchy Determines    Specific wins, deny always wins  │
│ 6. Capability = State      Every op changes state           │
│ 7. Everything Recorded     All API ops in audit logs        │
├─────────────────────────────────────────────────────────────┤
│ Use these to PREDICT Vault behavior in any situation!       │
└─────────────────────────────────────────────────────────────┘
```

---

## Applying Invariants to Exam Questions

| Question Pattern | Apply Invariant |
|------------------|-----------------|
| "What happens when X expires?" | #1: Everything Dies |
| "Can X be renewed forever?" | #2: Time Decays All |
| "Can X be recovered?" | #3: Irreversible Actions |
| "What is the default for X?" | #4: Silence = Defaults |
| "When policies conflict..." | #5: Hierarchy Determines |
| "What state is X in?" | #6: State Transition |
| "Is X operation logged?" | #7: Everything Recorded |

---

*From "Vault CLI Mastery" - [vaultmastery.org](https://vaultmastery.org)*
