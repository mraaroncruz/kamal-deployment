#!/bin/bash
# Check if all prerequisites are installed and configured

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Checking deployment prerequisites...${NC}"
echo

ERRORS=0
WARNINGS=0

# Function to check if command exists
check_command() {
    local cmd=$1
    local name=$2
    local install_url=$3
    
    if command -v $cmd &> /dev/null; then
        echo -e "${GREEN}✓${NC} $name is installed ($(command -v $cmd))"
        return 0
    else
        echo -e "${RED}✗${NC} $name is not installed"
        echo -e "  Install from: ${YELLOW}$install_url${NC}"
        ((ERRORS++))
        return 1
    fi
}

# Function to check file exists
check_file() {
    local file=$1
    local description=$2
    local action=$3
    
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $description exists"
        return 0
    else
        echo -e "${YELLOW}⚠${NC} $description not found"
        echo -e "  Action: ${YELLOW}$action${NC}"
        ((WARNINGS++))
        return 1
    fi
}

# Check required tools
echo -e "${BLUE}Checking required tools:${NC}"
check_command "terraform" "Terraform" "https://www.terraform.io/downloads"
check_command "ansible" "Ansible" "https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html"
check_command "kamal" "Kamal" "https://kamal-deploy.org/docs/installation"
check_command "docker" "Docker" "https://docs.docker.com/get-docker/"
check_command "jq" "jq (JSON processor)" "https://stedolan.github.io/jq/download/"
echo

# Check optional tools
echo -e "${BLUE}Checking optional tools:${NC}"
if check_command "op" "1Password CLI" "https://developer.1password.com/docs/cli/get-started/"; then
    # Check if signed in
    if op account list &> /dev/null; then
        echo -e "${GREEN}✓${NC} 1Password CLI is signed in"
    else
        echo -e "${YELLOW}⚠${NC} 1Password CLI is not signed in"
        echo -e "  Run: ${YELLOW}eval \$(op signin)${NC}"
        ((WARNINGS++))
    fi
fi
echo

# Check configuration files
echo -e "${BLUE}Checking configuration files:${NC}"
check_file "terraform/.env" "Terraform environment file" "Copy terraform/.env.example to terraform/.env and add your Hetzner API token"
check_file ".kamal/secrets" "Kamal secrets file" "Copy .kamal/secrets.example to .kamal/secrets and fill in your values"
check_file "Dockerfile" "Dockerfile" "Create a Dockerfile for your application (see examples/ directory)"
echo

# Check if Docker is running
echo -e "${BLUE}Checking Docker status:${NC}"
if docker info &> /dev/null; then
    echo -e "${GREEN}✓${NC} Docker daemon is running"
else
    echo -e "${RED}✗${NC} Docker daemon is not running"
    echo -e "  Start Docker and try again"
    ((ERRORS++))
fi
echo

# Check SSH key
echo -e "${BLUE}Checking SSH configuration:${NC}"
if [ -f ~/.ssh/id_rsa.pub ] || [ -f ~/.ssh/id_ed25519.pub ]; then
    echo -e "${GREEN}✓${NC} SSH public key found"
    echo -e "  Make sure this key is added to Hetzner Cloud"
else
    echo -e "${RED}✗${NC} No SSH public key found"
    echo -e "  Generate one with: ${YELLOW}ssh-keygen${NC}"
    ((ERRORS++))
fi
echo

# Summary
echo -e "${BLUE}Summary:${NC}"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed! You're ready to deploy.${NC}"
    echo
    echo -e "${BLUE}Next steps:${NC}"
    echo "1. Configure your secrets in terraform/.env and .kamal/secrets"
    echo "2. Update configuration files with your project details"
    echo "3. Run: just setup-staging"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ Found $WARNINGS warning(s) but no critical errors.${NC}"
    echo "You can proceed with deployment, but review the warnings above."
else
    echo -e "${RED}✗ Found $ERRORS error(s) and $WARNINGS warning(s).${NC}"
    echo "Please fix the errors above before proceeding."
    exit 1
fi