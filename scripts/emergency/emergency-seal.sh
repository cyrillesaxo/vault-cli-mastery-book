#!/bin/bash
#
# emergency-seal.sh
# Emergency seal Vault - USE ONLY IN EMERGENCIES
#
# This script seals Vault, stopping all operations.
# Unsealing requires the configured number of unseal keys.
#
# From "Vault CLI Mastery" - vaultmastery.org

set -euo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${RED}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    ⚠️  EMERGENCY SEAL ⚠️                       ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  This will:                                                  ║"
echo "║  • Stop ALL Vault operations                                 ║"
echo "║  • Terminate ALL active sessions                             ║"
echo "║  • Require unseal keys to resume                             ║"
echo "║                                                              ║"
echo "║  USE ONLY FOR:                                               ║"
echo "║  • Active security breach                                    ║"
echo "║  • Suspected key compromise                                  ║"
echo "║  • Emergency maintenance                                     ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo ""
read -p "Type 'SEAL' to confirm emergency seal: " CONFIRM

if [ "$CONFIRM" != "SEAL" ]; then
    echo "Aborted. Vault remains operational."
    exit 0
fi

echo ""
echo -e "${YELLOW}Recording seal event...${NC}"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
OPERATOR=${USER:-unknown}

# Log the event (if audit dir exists)
AUDIT_DIR="/var/log/vault"
if [ -d "$AUDIT_DIR" ]; then
    echo "{\"event\":\"emergency_seal\",\"timestamp\":\"$TIMESTAMP\",\"operator\":\"$OPERATOR\"}" \
        >> "$AUDIT_DIR/emergency-operations.log"
fi

echo -e "${RED}Sealing Vault...${NC}"
vault operator seal

echo ""
echo -e "${RED}╔══════════════════════════════════════════════════════════════╗"
echo "║  VAULT IS NOW SEALED                                         ║"
echo "║                                                              ║"
echo "║  To unseal:                                                  ║"
echo "║  1. Gather unseal key holders                                ║"
echo "║  2. Run: vault operator unseal <key>                         ║"
echo "║  3. Repeat until threshold reached                           ║"
echo -e "╚══════════════════════════════════════════════════════════════╝${NC}"
