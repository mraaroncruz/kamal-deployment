#!/bin/bash
# Generate Ansible inventory from Terraform outputs

set -e

# Check if environment is specified
if [ -z "$1" ]; then
    echo "Usage: $0 <staging|production>"
    exit 1
fi

ENV=$1
ANSIBLE_DIR="../ansible/inventory"

# Create inventory directory if it doesn't exist
mkdir -p "$ANSIBLE_DIR"

echo "Generating Ansible inventory for $ENV..."

# Get Terraform outputs
cd "$(dirname "$0")"

# Get project name from terraform variables
PROJECT_NAME=$(terraform output -json 2>/dev/null | jq -r '.project_name.value // "myapp"' || echo "myapp")

if [ "$ENV" == "staging" ]; then
    # Check if staging infrastructure exists
    if ! terraform output -json 2>/dev/null | jq -e '.staging_public_ip.value' >/dev/null; then
        echo "Error: Staging infrastructure not found. Run 'terraform apply -var-file=terraform.staging.tfvars' first."
        exit 1
    fi

    # Get staging server IP
    STAGING_IP=$(terraform output -json | jq -r '.staging_public_ip.value // empty')
    STAGING_PRIVATE_IP=$(terraform output -json | jq -r '.staging_private_ip.value // empty')

    # Generate staging inventory
    cat > "$ANSIBLE_DIR/staging.yml" <<EOF
all:
  children:
    staging:
      hosts:
        ${PROJECT_NAME}-staging:
          ansible_host: ${STAGING_IP}
          ansible_user: root
          private_ip: ${STAGING_PRIVATE_IP}

    app:
      hosts:
        ${PROJECT_NAME}-staging:

    data:
      hosts:
        ${PROJECT_NAME}-staging:

    monitoring:
      hosts:
        ${PROJECT_NAME}-staging:

  vars:
    environment: staging
    project_name: ${PROJECT_NAME}
    db_host: localhost
    db_port: 5432
    app_port: 3000
    prometheus_port: 9090
    grafana_port: 3000
    monitoring_enabled: true
EOF

    echo "Staging inventory generated at $ANSIBLE_DIR/staging.yml"
    echo "Staging server IP: $STAGING_IP"

elif [ "$ENV" == "production" ]; then
    # Check if production infrastructure exists
    if ! terraform output -json 2>/dev/null | jq -e '.prod_app_public_ip.value' >/dev/null; then
        echo "Error: Production infrastructure not found. Run 'terraform apply -var-file=terraform.production.tfvars' first."
        exit 1
    fi

    # Get production server IPs
    APP_IP=$(terraform output -json | jq -r '.prod_app_public_ip.value // empty')
    APP_PRIVATE_IP=$(terraform output -json | jq -r '.prod_app_private_ip.value // empty')
    DB_IP=$(terraform output -json | jq -r '.prod_db_public_ip.value // empty')
    DB_PRIVATE_IP=$(terraform output -json | jq -r '.prod_db_private_ip.value // empty')

    # Generate production inventory
    cat > "$ANSIBLE_DIR/production.yml" <<EOF
all:
  children:
    production:
      hosts:
        ${PROJECT_NAME}-prod-app:
          ansible_host: ${APP_IP}
          ansible_user: root
          private_ip: ${APP_PRIVATE_IP}
        ${PROJECT_NAME}-prod-db:
          ansible_host: ${DB_IP}
          ansible_user: root
          private_ip: ${DB_PRIVATE_IP}

    app:
      hosts:
        ${PROJECT_NAME}-prod-app:

    data:
      hosts:
        ${PROJECT_NAME}-prod-db:

    monitoring:
      hosts:
        ${PROJECT_NAME}-prod-app:

  vars:
    environment: production
    project_name: ${PROJECT_NAME}
    db_host: ${DB_PRIVATE_IP}
    db_port: 5432
    app_port: 3000
    prometheus_port: 9090
    grafana_port: 3000
    monitoring_enabled: true
EOF

    echo "Production inventory generated at $ANSIBLE_DIR/production.yml"
    echo "App server IP: $APP_IP"
    echo "DB server IP: $DB_IP (SSH only, PostgreSQL via private network)"

else
    echo "Error: Invalid environment. Use 'staging' or 'production'"
    exit 1
fi

# Also generate a JSON output for other tools
terraform output -json > "$ANSIBLE_DIR/${ENV}-outputs.json"
echo "Terraform outputs saved to $ANSIBLE_DIR/${ENV}-outputs.json"