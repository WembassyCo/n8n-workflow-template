#!/bin/bash
# Restore n8n Workflows and Data from Backup
# Usage: ./scripts/restore.sh <backup_file>

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$PROJECT_DIR/backups"

# Check if backup file is provided
if [ -z "$1" ]; then
    echo -e "${RED}❌ Error: No backup file specified${NC}"
    echo ""
    echo "Usage: ./scripts/restore.sh <backup_file>"
    echo ""
    echo "Available backups:"
    ls -1 "$BACKUP_DIR"/*.tar.gz 2>/dev/null | xargs -n1 basename || echo "  (No backups found)"
    exit 1
fi

BACKUP_NAME="$1"
BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"

# Check if backup file exists
if [ ! -f "$BACKUP_PATH" ]; then
    # Try with .tar.gz extension if not provided
    if [ -f "$BACKUP_PATH.tar.gz" ]; then
        BACKUP_PATH="$BACKUP_PATH.tar.gz"
    else
        echo -e "${RED}❌ Error: Backup file not found: $BACKUP_PATH${NC}"
        exit 1
    fi
fi

echo -e "${BLUE}🔄 Restoring from backup: $BACKUP_NAME${NC}"
echo ""

# Verify Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running${NC}"
    exit 1
fi

# Check if n8n is running
N8N_RUNNING=false
if docker ps | grep -q "n8n"; then
    N8N_RUNNING=true
    echo -e "${YELLOW}⚠️  n8n is currently running. It will be stopped during restore.${NC}"
    read -p "Continue? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Restore cancelled${NC}"
        exit 0
    fi
fi

# Stop n8n if running
if [ "$N8N_RUNNING" = true ]; then
    echo -e "${YELLOW}🛑 Stopping n8n...${NC}"
    cd "$PROJECT_DIR"
    
    if command -v docker-compose > /dev/null 2>&1; then
        docker-compose down
    else
        docker compose down
    fi
fi

# Create temp directory for extraction
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

# Extract backup
echo -e "${YELLOW}📦 Extracting backup archive...${NC}"
tar xzf "$BACKUP_PATH" -C "$TEMP_DIR"

# Find extracted folder
EXTRACTED_DIR=$(find "$TEMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -1)

if [ ! -d "$EXTRACTED_DIR" ]; then
    echo -e "${RED}❌ Error: Could not find extracted backup contents${NC}"
    exit 1
fi

# Restore workflow files
echo -e "${YELLOW}📁 Restoring workflow files...${NC}"
if [ -d "$EXTRACTED_DIR/workflows" ]; then
    rm -rf "$PROJECT_DIR/workflows"
    cp -r "$EXTRACTED_DIR/workflows" "$PROJECT_DIR/"
fi

# Restore configuration files
echo -e "${YELLOW}⚙️  Restoring configuration files...${NC}"
if [ -f "$EXTRACTED_DIR/docker-compose.yml" ]; then
    cp "$EXTRACTED_DIR/docker-compose.yml" "$PROJECT_DIR/"
fi

if [ -f "$EXTRACTED_DIR/README.md" ]; then
    cp "$EXTRACTED_DIR/README.md" "$PROJECT_DIR/"
fi

# Handle environment file carefully
if [ -f "$EXTRACTED_DIR/.env" ]; then
    echo -e "${YELLOW}⚠️  Environment file found in backup"${NC}
    if [ -f "$PROJECT_DIR/.env" ]; then
        echo -e "   Current .env will be backed up to .env.backup"
        cp "$PROJECT_DIR/.env" "$PROJECT_DIR/.env.backup"
    fi
    cp "$EXTRACTED_DIR/.env" "$PROJECT_DIR/.env"
fi

# Restore database if available
if [ -f "$EXTRACTED_DIR/database.sql" ] && [ -f "$EXTRACTED_DIR/n8n_data.tar.gz" ]; then
    echo -e "${YELLOW}🐘 Full backup detected. Starting services for database restore...${NC}"
    
    cd "$PROJECT_DIR"
    
    if command -v docker-compose > /dev/null 2>&1; then
        docker-compose up -d postgres
    else
        docker compose up -d postgres
    fi
    
    # Wait for PostgreSQL
    echo -e "${YELLOW}⏳ Waiting for PostgreSQL to be ready...${NC}"
    sleep 5
    
    POSTGRES_CONTAINER=$(docker ps --filter "name=postgres" --format "{{.Names}}" | head -1)
    
    if [ -n "$POSTGRES_CONTAINER" ]; then
        POSTGRES_DB=$(grep POSTGRES_DB "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2 || echo "n8n")
        POSTGRES_USER=$(grep POSTGRES_USER "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2 || echo "n8n")
        
        echo -e "${YELLOW}🔄 Restoring database...${NC}"
        docker exec -i "$POSTGRES_CONTAINER" psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" < "$EXTRACTED_DIR/database.sql" 2>/dev/null || {
            echo -e "${YELLOW}⚠️  Warning: Database restore may have had issues${NC}"
        }
        
        # Restore n8n data volume
        echo -e "${YELLOW}🐳 Restoring n8n data volume...${NC}"
        
        if command -v docker-compose > /dev/null 2>&1; then
            docker-compose up -d n8n
        else
            docker compose up -d n8n
        fi
        
        N8N_CONTAINER=$(docker ps --filter "name=n8n" --format "{{.Names}}" | head -1)
        
        if [ -n "$N8N_CONTAINER" ]; then
            docker exec -i "$N8N_CONTAINER" tar xzf - -C / < "$EXTRACTED_DIR/n8n_data.tar.gz" 2>/dev/null || {
                echo -e "${YELLOW}⚠️  Warning: n8n volume restore may have had issues${NC}"
            }
        fi
    fi
else
    echo -e "${YELLOW}ℹ️  Partial backup - database and volume data not restored${NC}"
fi

echo ""
echo -e "${GREEN}✅ Restore completed!${NC}"
echo ""
echo -e "${BLUE}To start n8n, run:${NC}"
echo -e "  ./scripts/start.sh"
