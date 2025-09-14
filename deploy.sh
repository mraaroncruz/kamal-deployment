#!/bin/bash
# Quick deployment script for Kamal

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default environment
ENV=${1:-staging}

# Check if environment is valid
if [[ "$ENV" != "staging" && "$ENV" != "production" ]]; then
    echo -e "${RED}Error: Invalid environment. Use 'staging' or 'production'${NC}"
    exit 1
fi

echo -e "${GREEN}Deploying to $ENV...${NC}"

# Check if .kamal/secrets exists
if [ ! -f .kamal/secrets ]; then
    echo -e "${RED}Error: .kamal/secrets not found. Copy .kamal/secrets.example and fill in your values.${NC}"
    exit 1
fi

# Source the secrets
source .kamal/secrets

# Check if required environment variables are set
if [ -z "$KAMAL_REGISTRY_PASSWORD" ]; then
    echo -e "${RED}Error: KAMAL_REGISTRY_PASSWORD not set in .kamal/secrets${NC}"
    exit 1
fi

# Run the deployment
echo -e "${YELLOW}Running kamal deploy -d $ENV${NC}"
kamal deploy -d $ENV

# Show status after deployment
echo -e "${GREEN}Deployment complete! Checking status...${NC}"
kamal app details -d $ENV

echo -e "${GREEN}Done! Your app is deployed to $ENV.${NC}"

# Show logs hint
echo -e "${YELLOW}To view logs, run: kamal app logs -d $ENV${NC}"