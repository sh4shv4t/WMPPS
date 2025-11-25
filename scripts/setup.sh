#!/bin/bash

# Wildlife Monitoring and Poaching Prevention System
# Setup Script

set -e

echo "======================================"
echo "WMPPS Setup Script"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Error: Docker is not installed.${NC}"
    echo "Please install Docker from https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker Compose is installed (v2 plugin or standalone)
if ! docker compose version &> /dev/null && ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}Error: Docker Compose is not installed.${NC}"
    echo "Please install Docker Compose from https://docs.docker.com/compose/install/"
    exit 1
fi

echo -e "${GREEN}✓ Docker and Docker Compose are installed${NC}"
echo ""

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating .env file from .env.example...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✓ .env file created${NC}"
    echo -e "${YELLOW}⚠ Please update .env with your configuration${NC}"
    echo ""
fi

# Create necessary directories
echo "Creating necessary directories..."
mkdir -p src/backend/app/models
mkdir -p src/backend/app/controllers
mkdir -p src/backend/app/services
mkdir -p src/backend/app/utils
mkdir -p src/backend/tests
mkdir -p src/frontend/src
mkdir -p database
mkdir -p docker
mkdir -p scripts
echo -e "${GREEN}✓ Directories created${NC}"
echo ""

# Start services
echo "Starting Docker containers..."
docker compose up -d

# Wait for database to be ready
echo "Waiting for database to be ready..."
sleep 10

# Check if database is healthy
docker compose exec -T db pg_isready -U wmpps_user -d wmpps_db
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Database is ready${NC}"
else
    echo -e "${RED}✗ Database is not ready${NC}"
    exit 1
fi

# Initialize database schema
echo "Initializing database schema..."
docker compose exec -T db psql -U wmpps_user -d wmpps_db -f /docker-entrypoint-initdb.d/schema.sql
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Schema created${NC}"
else
    echo -e "${YELLOW}⚠ Schema may already exist or failed to create${NC}"
fi

# Seed database
echo "Seeding database with sample data..."
docker compose exec -T db psql -U wmpps_user -d wmpps_db -f /docker-entrypoint-initdb.d/seed_data.sql
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Sample data inserted${NC}"
else
    echo -e "${YELLOW}⚠ Sample data may already exist or failed to insert${NC}"
fi

echo ""
echo "======================================"
echo -e "${GREEN}Setup completed successfully!${NC}"
echo "======================================"
echo ""
echo "Services are running:"
echo "  - Backend API:  http://localhost:5000"
echo "  - Frontend:     http://localhost:3000"
echo "  - Database:     localhost:5432"
echo "  - Redis:        localhost:6379"
echo ""
echo "Default credentials:"
echo "  Admin:   admin@wmpps.org / password123"
echo "  Manager: manager@wmpps.org / password123"
echo "  Ranger:  ranger1@wmpps.org / password123"
echo ""
echo "To stop services: docker compose down"
echo "To view logs: docker compose logs -f"
echo ""

