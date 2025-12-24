# HashiCorp Vault Associate Certification Prep

> *Complete exam guide from "Vault CLI Mastery"*

## Exam Overview

| Attribute | Detail |
|-----------|--------|
| **Exam Code** | Vault Associate (002) |
| **Duration** | 60 minutes |
| **Questions** | 57 multiple choice |
| **Passing Score** | ~70% |
| **Cost** | $70.50 USD |
| **Validity** | 2 years |

## Time to Certification

Using this book:

| Your Background | Estimated Time |
|-----------------|----------------|
| New to Vault | 4-6 weeks |
| Some experience | 2-3 weeks |
| Daily Vault user | 1-2 weeks |

---

## Exam Domains → Book Chapters

### Domain 1: Authentication Methods (15%)

| Objective | Book Chapter |
|-----------|--------------|
| Describe authentication methods | Ch. 20 |
| Choose an authentication method | Ch. 20, 41 |
| Differentiate human vs. machine auth | Ch. 20 |
| Describe AppRole auth method | Ch. 20 |
| Explain the Vault agent | Ch. 42 |

**Key Concept:** Auth = proving identity  
**E.A.T.:** `vault auth enable <method>`

### Domain 2: Vault Policies (15%)

| Objective | Book Chapter |
|-----------|--------------|
| Illustrate policy value | Ch. 21 |
| Describe policy syntax | Ch. 21, Appendix G |
| Identify capabilities | Ch. 21 |
| Define policy paths | Ch. 21 |
| Use CLI for policy management | Ch. 21 |

**Key Concept:** Policies = authorization language  
**Invariant:** #5 Hierarchy Determines Outcome

### Domain 3: Vault Tokens (10%)

| Objective | Book Chapter |
|-----------|--------------|
| Describe token types | Ch. 39 |
| Configure token TTLs | Ch. 39, 14 |
| Identify orphan tokens | Ch. 39 |
| Describe token accessors | Ch. 39 |
| Explain token revocation | Ch. 39, 13 |

**Key Concept:** Tokens always expire  
**Invariant:** #1 Everything Dies

### Domain 4: Secrets Engines (20%)

| Objective | Book Chapter |
|-----------|--------------|
| Choose a secrets engine | Ch. 5 |
| Static vs. dynamic secrets | Ch. 22, 24 |
| Define secrets engine paths | Ch. 8 |
| Use CLI for secrets lifecycle | Ch. 9 |
| Describe KV secrets engine | Ch. 22 |
| Describe Transit secrets engine | Ch. 26 |

**Key Concept:** Static = stored; Dynamic = generated  
**E.A.T.:** All operations follow Engine-Action-Target

### Domain 5: Vault Architecture (10%)

| Objective | Book Chapter |
|-----------|--------------|
| Describe Vault architecture | Ch. 8 |
| Explain seal/unseal process | Ch. 8, 36 |
| Describe storage backends | Ch. 36, 41 |
| Explain high availability | Ch. 36 |
| Describe disaster recovery | Ch. 36 |

**Key Concept:** Storage + Barrier + HTTP API

### Domain 6: Encryption as a Service (10%)

| Objective | Book Chapter |
|-----------|--------------|
| Configure Transit engine | Ch. 26 |
| Encrypt and decrypt data | Ch. 26 |
| Rotate encryption keys | Ch. 26 |
| Describe key versions | Ch. 26 |

**Key Concept:** Encrypt without exposing keys  
**Invariant:** #3 Some Actions Are Irreversible

### Domain 7: Vault Leases (10%)

| Objective | Book Chapter |
|-----------|--------------|
| Explain lease concepts | Ch. 14 |
| Renew leases | Ch. 14 |
| Revoke leases | Ch. 14 |
| TTL vs. max_TTL | Ch. 14 |

**Key Concept:** Leases bind secrets to time  
**Invariant:** #2 Time Decays All

### Domain 8: Vault CLI (10%)

| Objective | Book Chapter |
|-----------|--------------|
| Authenticate with CLI | Ch. 9, 20 |
| Configure environment variables | Ch. 9 |
| Use vault read/write/delete | Ch. 9 |
| Get help for commands | Ch. 9 |
| Understand output formats | Ch. 9 |

**E.A.T. Framework:** Every command is `vault <action> <engine>/<target>`

---

## Sample Questions

### Q1: Authentication
**Which authentication method is recommended for Kubernetes pods?**
- A) UserPass
- B) AppRole
- C) Kubernetes
- D) LDAP

**Answer: C** — Kubernetes auth uses service account tokens.

### Q2: Policies
**When two policies conflict, which wins?**
- A) First applied
- B) Most permissive
- C) Most restrictive (deny wins)
- D) Random

**Answer: C** — Deny always wins (Invariant #5).

### Q3: Tokens
**What happens when a parent token is revoked?**
- A) Nothing
- B) Children expire at TTL
- C) All children also revoked
- D) Children become orphans

**Answer: C** — Revocation cascades (Invariant #1).

### Q4: Secrets Engines
**Which generates credentials on-demand?**
- A) KV v1
- B) KV v2
- C) Database
- D) Cubbyhole

**Answer: C** — Database engine creates dynamic credentials.

### Q5: Architecture
**Default unseal key configuration?**
- A) 1 of 1
- B) 3 of 5
- C) 5 of 5
- D) 2 of 3

**Answer: B** — 3 of 5 shares by default (Shamir).

---

## Using Invariants on Exam

| Question Pattern | Apply Invariant |
|------------------|-----------------|
| "What happens when X expires?" | #1: Everything Dies |
| "Can X be renewed forever?" | #2: Time Decays All |
| "Can X be recovered?" | #3: Irreversible Actions |
| "What is the default?" | #4: Silence = Defaults |
| "When policies conflict..." | #5: Hierarchy Determines |

---

## One-Week Study Plan

| Day | Focus | Chapters |
|-----|-------|----------|
| 1 | Architecture | Ch. 8, 36 |
| 2 | Auth Methods | Ch. 20 |
| 3 | Policies | Ch. 21 |
| 4 | Tokens + Leases | Ch. 39, 14 |
| 5 | Secrets Engines | Ch. 22, 24, 26 |
| 6 | CLI + Practice | Ch. 9 |
| 7 | Review | All |

---

## Exam Day Tips

1. **Read carefully** — Subtle wording matters
2. **Eliminate wrong answers** — Usually 1-2 obvious
3. **Apply Invariants** — They predict behavior
4. **Flag and return** — Don't get stuck
5. **Time management** — ~1 min per question

---

*Full certification prep guide available in the book at [vaultmastery.org](https://vaultmastery.org)*
