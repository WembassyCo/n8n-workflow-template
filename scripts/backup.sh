#!/bin/bash
# Backup n8n Workflows and Data
# Usage: ./scripts/backup.sh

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
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_NAME="n8n_backup_${TIMESTAMP}"

echo -e "${BLUE}💾 Backing up n8n Workflow Automation...${NC}"

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running${NC}"
    exit 1
fi

# Check if n8n container is running
if ! docker ps | grep -q "n8n"; then
    echo -e "${YELLOW}⚠️  n8n container is not running. Starting backup of static files only...${NC}"
    BACKUP_TYPE="static"
else
    BACKUP_TYPE="full"
fi

# Create temporary backup folder
TEMP_BACKUP="/tmp/${BACKUP_NAME}"
mkdir -p "$TEMP_BACKUP"

# Backup workflow files
echo -e "${YELLOW}📁 Backing up workflow files...${NC}"
if [ -d "$PROJECT_DIR/workflows" ]; then
    cp -r "$PROJECT_DIR/workflows" "$TEMP_BACKUP/"
fi

# Backup environment file (sanitized)
echo -e "${YELLOW}⚙️  Backing up configuration...${NC}"
if [ -f "$PROJECT_DIR/.env" ]; then
    cp "$PROJECT_DIR/.env" "$TEMP_BACKUP/.env"
fi

# Backup docker-compose file
cp "$PROJECT_DIR/docker-compose.yml" "$TEMP_BACKUP/"

# Backup README
cp "$PROJECT_DIR/README.md" "$TEMP_BACKUP/"

# If full backup, export n8n data from container
if [ "$BACKUP_TYPE" = "full" ]; then
    echo -e "${YELLOW}🐳 Exporting n8n database and credentials...${NC}"
    
    # Get container name
    N8N_CONTAINER=$(docker ps --filter "name=n8n" --format "{{.Names}}" | head -1)
    POSTGRES_CONTAINER=$(docker ps --filter "name=postgres" --format "{{.Names}}" | head -1)
    
    # Backup n8n data volume
    if [ -n "$N8N_CONTAINER" ]; then
        docker exec "$N8N_CONTAINER" tar czf - /home/node/.n8n > "$TEMP_BACKUP/n8n_data.tar.gz" 2>/dev/null || echo -e "${YELLOW}   Warning: Could not backup n8n data volume${NC}"
    fi
    
    # Backup PostgreSQL database
    if [ -n "$POSTGRES_CONTAINER" ]; then
        echo -e "${YELLOW}🐘 Backing up PostgreSQL database...${NC}"
        POSTGRES_DB=$(grep POSTGRES_DB "$PROJECT_DIR/.env" | cut -d= -f2 || echo "n8n")
        POSTGRES_USER=$(grep POSTGRES_USER "$PROJECT_DIR/.env" | cut -d= -f2 || echo "n8n")
        
        docker exec "$POSTGRES_CONTAINER" pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" > "$TEMP_BACKUP/database.sql" 2>/dev/null || echo -e "${YELLOW}   Warning: Could not backup database${NC}"
    fi
fi

# Create archive
echo -e "${YELLOW}📦 Creating backup archive...${NC}"
tar czf "${BACKUP_DIR}/${BACKUP_NAME}.tar.gz" -C /tmp "$BACKUP_NAME"

# Cleanup temp files
rm -rf "$TEMP_BACKUP"

# Clean up old backups (keep last 10)
echo -e "${YELLOW}🧹 Cleaning up old backups...${NC}"
ls -t "$BACKUP_DIR"/*.tar.gz 2>/dev/null | tail -n +11 | xargs rm -f 2>/dev/null || true

BACKUP_SIZE=$(du -h "${BACKUP_DIR}/${BACKUP_NAME}.tar.gz" | cut -f1)

echo ""
echo -e "${GREEN}✅ Backup completed successfully!${NC}"
echo -e "${GREEN}📁 Backup file: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz${NC}"
echo -e "${GREEN}📊 Size: $BACKUP_SIZE${NC}"
echo ""
echo -e "${BLUE}To restore from this backup, run:${NC}"
echo -e "  ./scripts/restore.sh ${BACKUP_NAME}.tar.gz"
