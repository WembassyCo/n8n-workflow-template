#!/bin/bash
# Start n8n Workflow Automation Stack
# Usage: ./scripts/start.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${GREEN}🚀 Starting n8n Workflow Automation Stack...${NC}"

# Check if .env file exists
if [ ! -f "$PROJECT_DIR/.env" ]; then
    echo -e "${YELLOW}⚠️  .env file not found. Copying from .env.example...${NC}"
    cp "$PROJECT_DIR/.env.example" "$PROJECT_DIR/.env"
    echo -e "${YELLOW}⚠️  Please edit .env with your actual credentials before continuing.${NC}"
    exit 1
fi

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running. Please start Docker first.${NC}"
    exit 1
fi

# Check if docker-compose is available
if command -v docker-compose > /dev/null 2>&1; then
    COMPOSE_CMD="docker-compose"
elif docker compose version > /dev/null 2>&1; then
    COMPOSE_CMD="docker compose"
else
    echo -e "${RED}❌ Neither docker-compose nor docker compose found. Please install Docker Compose.${NC}"
    exit 1
fi

# Create necessary directories
mkdir -p "$PROJECT_DIR/workflows"
mkdir -p "$PROJECT_DIR/backups"

cd "$PROJECT_DIR"

# Pull latest images
echo -e "${YELLOW}📥 Pulling latest images...${NC}"
$COMPOSE_CMD pull

# Start services
echo -e "${YELLOW}🐳 Starting containers...${NC}"
$COMPOSE_CMD up -d

# Wait for n8n to be healthy
echo -e "${YELLOW}⏳ Waiting for n8n to be ready...${NC}"
ATTEMPTS=0
MAX_ATTEMPTS=30

while [ $ATTEMPTS -lt $MAX_ATTEMPTS ]; do
    if curl -s http://localhost:5678/healthz > /dev/null 2>&1; then
        echo -e "${GREEN}✅ n8n is ready!${NC}"
        break
    fi
    ATTEMPTS=$((ATTEMPTS + 1))
    echo -e "${YELLOW}   Attempt $ATTEMPTS/$MAX_ATTEMPTS...${NC}"
    sleep 2
done

if [ $ATTEMPTS -eq $MAX_ATTEMPTS ]; then
    echo -e "${RED}❌ n8n failed to start within expected time. Check logs: docker-compose logs n8n${NC}"
    exit 1
fi

# Display access information
echo ""
echo -e "${GREEN}🎉 n8n Workflow Automation is running!${NC}"
echo ""
echo -e "${GREEN}Access Information:${NC}"
echo -e "  🌐 Web UI:    http://localhost:5678"
echo -e "  👤 Username:  $(grep N8N_BASIC_AUTH_USER .env | cut -d= -f2)"
echo -e "  🔑 Password:  $(grep N8N_BASIC_AUTH_PASSWORD .env | cut -d= -f2)"
echo ""
echo -e "${YELLOW}📋 Next Steps:${NC}"
echo -e "  1. Open http://localhost:5678 in your browser"
echo -e "  2. Configure API credentials (Typeform, Notion, Mailchimp, Slack)"
echo -e "  3. Import workflow from workflows/lead-capture-workflow.json"
echo ""
echo -e "${YELLOW}📚 Documentation:${NC}"
echo -e "  - Setup Guide: ./README.md"
echo ""
