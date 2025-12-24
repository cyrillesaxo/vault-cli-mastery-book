# Contributing to Vault CLI Mastery

Thank you for your interest in contributing! This repository contains code examples and resources from the book "Vault CLI Mastery."

## How to Contribute

### Reporting Issues

- **Errors in examples:** If you find a bug or error in any code example, please open an issue with:
  - The file path
  - What's wrong
  - Expected behavior
  - Your Vault version

- **Outdated information:** If something is outdated due to Vault changes, let us know.

### Submitting Changes

1. Fork the repository
2. Create a feature branch (`git checkout -b fix/policy-example`)
3. Make your changes
4. Test your changes against a Vault dev server
5. Commit with clear messages (`git commit -m 'Fix glob pattern in policy'`)
6. Push to your fork (`git push origin fix/policy-example`)
7. Open a Pull Request

### What We Accept

✅ **Yes:**
- Bug fixes in code examples
- Additional working examples
- Improved documentation
- New lab exercises
- Script improvements

❌ **No:**
- Book content changes (open an issue instead)
- Marketing material changes
- Changes that break existing examples

### Code Standards

- All scripts should be POSIX-compatible (use `#!/bin/bash` or `#!/bin/sh`)
- Include comments explaining what the code does
- Test on Vault 1.15+ before submitting
- Follow existing formatting style

### Testing Your Changes

```bash
# Start dev server
vault server -dev -dev-root-token-id="root"

# In another terminal
export VAULT_ADDR='http://127.0.0.1:8200'
export VAULT_TOKEN='root'

# Run your examples
./your-script.sh
```

## Questions?

- For book-related questions: [vaultmastery.org](https://vaultmastery.org)
- For code issues: Open a GitHub issue

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
