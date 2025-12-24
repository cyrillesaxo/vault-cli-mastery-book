#!/bin/bash
#
# vault-health-check.sh
# Comprehensive Vault health check
#
# Usage: ./vault-health-check.sh
# Exit codes: 0=healthy, 1=warning, 2=critical
#
# From "Vault CLI Mastery" - vaultmastery.org

set -euo pipefail

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

EXIT_CODE=0

echo "================================"
echo "Vault Health Check"
echo "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
echo "================================"
echo ""

# Check 1: Vault server reachable
echo -n "1. Server reachable... "
if vault status &>/dev/null; then
    echo -e "${GREEN}OK${NC}"
else
    echo -e "${RED}FAILED${NC}"
    echo "   Cannot connect to Vault at $VAULT_ADDR"
    exit 2
fi

# Check 2: Seal status
echo -n "2. Seal status... "
SEALED=$(vault status -format=json | jq -r '.sealed')
if [ "$SEALED" = "false" ]; then
    echo -e "${GREEN}Unsealed${NC}"
else
    echo -e "${RED}SEALED${NC}"
    echo "   Vault is sealed! Operations will fail."
    exit 2
fi

# Check 3: HA status (if applicable)
echo -n "3. HA status... "
HA_ENABLED=$(vault status -format=json | jq -r '.ha_enabled')
if [ "$HA_ENABLED" = "true" ]; then
    IS_LEADER=$(vault status -format=json | jq -r '.is_self')
    LEADER_ADDR=$(vault status -format=json | jq -r '.leader_address')
    if [ "$IS_LEADER" = "true" ]; then
        echo -e "${GREEN}Leader${NC}"
    else
        echo -e "${GREEN}Standby (Leader: $LEADER_ADDR)${NC}"
    fi
else
    echo -e "${YELLOW}Not HA${NC}"
fi

# Check 4: Token authentication
echo -n "4. Authentication... "
if vault token lookup &>/dev/null; then
    echo -e "${GREEN}Authenticated${NC}"
else
    echo -e "${YELLOW}Not authenticated${NC}"
    EXIT_CODE=1
fi

# Check 5: Audit devices
echo -n "5. Audit devices... "
AUDIT_COUNT=$(vault audit list -format=json 2>/dev/null | jq 'keys | length' 2>/dev/null || echo "0")
if [ "$AUDIT_COUNT" -gt 0 ]; then
    echo -e "${GREEN}Enabled ($AUDIT_COUNT device(s))${NC}"
else
    echo -e "${YELLOW}No audit devices enabled${NC}"
    EXIT_CODE=1
fi

# Check 6: Secrets engines
echo -n "6. Secrets engines... "
SECRETS_COUNT=$(vault secrets list -format=json 2>/dev/null | jq 'keys | length' 2>/dev/null || echo "0")
echo -e "${GREEN}$SECRETS_COUNT enabled${NC}"

# Check 7: Auth methods
echo -n "7. Auth methods... "
AUTH_COUNT=$(vault auth list -format=json 2>/dev/null | jq 'keys | length' 2>/dev/null || echo "0")
echo -e "${GREEN}$AUTH_COUNT enabled${NC}"

# Check 8: Version
echo -n "8. Version... "
VERSION=$(vault status -format=json | jq -r '.version')
echo -e "${GREEN}$VERSION${NC}"

echo ""
echo "================================"

if [ $EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}Overall: HEALTHY${NC}"
elif [ $EXIT_CODE -eq 1 ]; then
    echo -e "${YELLOW}Overall: WARNING${NC}"
else
    echo -e "${RED}Overall: CRITICAL${NC}"
fi

echo "================================"
exit $EXIT_CODE
