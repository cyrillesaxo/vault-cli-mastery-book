#!/bin/bash
#
# check-token-ttl.sh
# Check current token TTL and warn if expiring soon
#
# Usage: ./check-token-ttl.sh [warning_threshold_seconds]
#
# From "Vault CLI Mastery" - vaultmastery.org

set -euo pipefail

WARNING_THRESHOLD=${1:-300}  # Default: warn if < 5 minutes

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Check if logged in
if ! vault token lookup &>/dev/null; then
    echo -e "${RED}ERROR: Not authenticated to Vault${NC}"
    echo "Run: vault login"
    exit 1
fi

# Get token info
TOKEN_INFO=$(vault token lookup -format=json)

TTL=$(echo "$TOKEN_INFO" | jq -r '.data.ttl')
EXPIRE_TIME=$(echo "$TOKEN_INFO" | jq -r '.data.expire_time')
DISPLAY_NAME=$(echo "$TOKEN_INFO" | jq -r '.data.display_name')
POLICIES=$(echo "$TOKEN_INFO" | jq -r '.data.policies | join(", ")')
RENEWABLE=$(echo "$TOKEN_INFO" | jq -r '.data.renewable')

echo "================================"
echo "Token Information"
echo "================================"
echo "Display Name: $DISPLAY_NAME"
echo "Policies: $POLICIES"
echo "Renewable: $RENEWABLE"
echo ""

if [ "$TTL" = "0" ]; then
    echo -e "${GREEN}TTL: Never expires (root or no TTL)${NC}"
elif [ "$TTL" -lt "$WARNING_THRESHOLD" ]; then
    echo -e "${RED}⚠️  WARNING: Token expires in ${TTL}s (< ${WARNING_THRESHOLD}s threshold)${NC}"
    echo -e "${RED}Expires at: $EXPIRE_TIME${NC}"
    
    if [ "$RENEWABLE" = "true" ]; then
        echo ""
        echo "To renew: vault token renew"
    else
        echo ""
        echo "Token is NOT renewable. Re-authenticate before expiry."
    fi
    exit 1
else
    HOURS=$((TTL / 3600))
    MINUTES=$(((TTL % 3600) / 60))
    SECONDS=$((TTL % 60))
    echo -e "${GREEN}TTL: ${HOURS}h ${MINUTES}m ${SECONDS}s${NC}"
    echo "Expires at: $EXPIRE_TIME"
fi

echo "================================"
