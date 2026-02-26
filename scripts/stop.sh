#!/bin/bash
# Stop n8n Workflow Automation Stack
# Usage: ./scripts/stop.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${YELLOW}🛑 Stopping n8n Workflow Automation Stack...${NC}"

cd "$PROJECT_DIR"

# Check which compose command is available
if command -v docker-compose > /dev/null 2>&1; then
    COMPOSE_CMD="docker-compose"
elif docker compose version > /dev/null 2>&1; then
    COMPOSE_CMD="docker compose"
else
    echo -e "${RED}❌ Docker Compose not found${NC}"
    exit 1
fi

# Stop containers
$COMPOSE_CMD down

echo -e "${GREEN}✅ n8n stack stopped successfully${NC}"
