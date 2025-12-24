# Lab 1: E.A.T. Framework Practice

**Duration:** 30 minutes  
**Difficulty:** Beginner  
**Prerequisites:** Vault dev server running

## Objective

Learn to parse and construct Vault commands using the E.A.T. (Engine-Action-Target) framework.

## Setup

```bash
# Start dev server
vault server -dev -dev-root-token-id="root"

# In another terminal
export VAULT_ADDR='http://127.0.0.1:8200'
export VAULT_TOKEN='root'
```

---

## Exercise 1: Parse These Commands

Identify the **Engine**, **Action**, and **Target** for each command.

### Command 1
```bash
vault secrets enable -path=payments kv-v2
```

<details>
<summary>Answer</summary>

| Component | Value |
|-----------|-------|
| Engine | `secrets` |
| Action | `enable` |
| Target | `-path=payments` + `kv-v2` |

</details>

### Command 2
```bash
vault kv put secret/myapp password=s3cr3t
```

<details>
<summary>Answer</summary>

| Component | Value |
|-----------|-------|
| Engine | `kv` |
| Action | `put` |
| Target | `secret/myapp` |

</details>

### Command 3
```bash
vault token revoke -accessor abc123
```

<details>
<summary>Answer</summary>

| Component | Value |
|-----------|-------|
| Engine | `token` |
| Action | `revoke` |
| Target | `-accessor abc123` |

</details>

### Command 4
```bash
vault auth enable -path=corp ldap
```

<details>
<summary>Answer</summary>

| Component | Value |
|-----------|-------|
| Engine | `auth` |
| Action | `enable` |
| Target | `-path=corp` + `ldap` |

</details>

### Command 5
```bash
vault lease renew -increment=30m database/creds/readonly/abcd1234
```

<details>
<summary>Answer</summary>

| Component | Value |
|-----------|-------|
| Engine | `lease` |
| Action | `renew` |
| Target | `database/creds/readonly/abcd1234` |

</details>

---

## Exercise 2: Construct Commands

Given the requirements, construct the correct Vault command.

### Task 1
**Requirement:** Enable the transit secrets engine at path `encryption`

<details>
<summary>Answer</summary>

```bash
vault secrets enable -path=encryption transit
```

</details>

### Task 2
**Requirement:** Read a secret at `secret/prod/database`

<details>
<summary>Answer</summary>

```bash
vault kv get secret/prod/database
```

</details>

### Task 3
**Requirement:** List all authentication methods

<details>
<summary>Answer</summary>

```bash
vault auth list
```

</details>

### Task 4
**Requirement:** Create a policy named `app-reader` from file `policy.hcl`

<details>
<summary>Answer</summary>

```bash
vault policy write app-reader policy.hcl
```

</details>

### Task 5
**Requirement:** Disable the secrets engine mounted at `old-secrets/`

<details>
<summary>Answer</summary>

```bash
vault secrets disable old-secrets/
```

</details>

---

## Exercise 3: Hands-On Practice

Run these commands and observe the output.

### Step 1: Enable a secrets engine

```bash
# Enable KV v2 at custom path
vault secrets enable -path=lab kv-v2

# Verify
vault secrets list
```

**Question:** What does the `Type` column show for your new engine?

### Step 2: Write and read secrets

```bash
# Write a secret
vault kv put lab/myapp \
    username=admin \
    password=secretpassword123

# Read it back
vault kv get lab/myapp

# Read only the password
vault kv get -field=password lab/myapp
```

**Question:** What version number is shown?

### Step 3: Update and version

```bash
# Update the secret
vault kv put lab/myapp \
    username=admin \
    password=newpassword456

# Read current version
vault kv get lab/myapp

# Read version 1
vault kv get -version=1 lab/myapp
```

**Question:** How do the two versions differ?

### Step 4: Delete and recover

```bash
# Soft delete
vault kv delete lab/myapp

# Try to read (should fail)
vault kv get lab/myapp

# Undelete
vault kv undelete -versions=2 lab/myapp

# Read again (should work)
vault kv get lab/myapp
```

**Question:** What's the difference between `delete` and `destroy`?

### Step 5: Clean up

```bash
# Disable the engine (WARNING: destroys all data)
vault secrets disable lab/
```

---

## Exercise 4: E.A.T. Prediction

For each scenario, predict what command you need WITHOUT looking it up.

### Scenario A
You need to create a token with a 2-hour TTL.

<details>
<summary>Predicted Command</summary>

**Reasoning:**
- Engine: `token` (working with tokens)
- Action: `create` (making a new one)
- Target: options like `-ttl=2h`

```bash
vault token create -ttl=2h
```

</details>

### Scenario B
You need to revoke all leases under `database/creds/readonly/`

<details>
<summary>Predicted Command</summary>

**Reasoning:**
- Engine: `lease` (working with leases)
- Action: `revoke` (terminating)
- Target: `-prefix database/creds/readonly/`

```bash
vault lease revoke -prefix database/creds/readonly/
```

</details>

### Scenario C
You need to rotate a transit encryption key named `app-key`

<details>
<summary>Predicted Command</summary>

**Reasoning:**
- Engine: Working with transit keys
- Action: `write` (changing state)
- Target: `transit/keys/app-key/rotate`

```bash
vault write -f transit/keys/app-key/rotate
```

Note: The `-f` flag is needed because there's no data payload.

</details>

---

## Validation Checklist

- [ ] I can identify Engine, Action, and Target in any command
- [ ] I can construct commands from requirements
- [ ] I understand the difference between `delete` and `destroy`
- [ ] I can predict commands for new scenarios

---

## Next Steps

- [Lab 2: Seven Invariants](lab-02-invariants.md)
- [Lab 3: Authentication Methods](lab-03-auth.md)

---

*From "Vault CLI Mastery" - [vaultmastery.org](https://vaultmastery.org)*
