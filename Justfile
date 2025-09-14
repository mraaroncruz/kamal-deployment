# Deployment automation for quick cloud deployment
# https://github.com/casey/just

# Default command - show available commands
default:
  @just --list --list-heading $'Available commands:\n' --list-prefix "  "

# ===== INFRASTRUCTURE (TERRAFORM) =====

# Initialize Terraform for staging
[group('infrastructure')]
tf-init-staging:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform init

# Plan Terraform changes for staging
[group('infrastructure')]
tf-plan-staging:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform plan -var-file=terraform.staging.tfvars

# Apply Terraform changes for staging (creates/updates infrastructure)
[group('infrastructure')]
tf-apply-staging:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform apply -var-file=terraform.staging.tfvars

# Destroy staging infrastructure (WARNING: This will delete servers!)
[group('infrastructure')]
tf-destroy-staging:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform destroy -var-file=terraform.staging.tfvars

# Show staging infrastructure outputs
[group('infrastructure')]
tf-output-staging:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform output

# Generate Ansible inventory from Terraform outputs for staging
[group('infrastructure')]
tf-inventory-staging:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && ./generate-ansible-inventory.sh staging

# Initialize Terraform for production
[group('infrastructure')]
tf-init-prod:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform init

# Plan Terraform changes for production
[group('infrastructure')]
tf-plan-prod:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform plan -var-file=terraform.production.tfvars

# Apply Terraform changes for production (creates/updates infrastructure)
[group('infrastructure')]
tf-apply-prod:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform apply -var-file=terraform.production.tfvars

# Destroy production infrastructure (WARNING: This will delete servers!)
[group('infrastructure')]
tf-destroy-prod:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform destroy -var-file=terraform.production.tfvars

# Show production infrastructure outputs
[group('infrastructure')]
tf-output-prod:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && terraform output

# Generate Ansible inventory from Terraform outputs for production
[group('infrastructure')]
tf-inventory-prod:
  #!/usr/bin/env bash
  cd terraform && [ -f .env ] && source .env && ./generate-ansible-inventory.sh production

# ===== SERVER CONFIGURATION (ANSIBLE) =====

# Run Ansible playbook for staging
[group('configuration')]
ansible-staging:
  cd ansible && ansible-playbook -i inventory/staging.yml main.yml

# Run Ansible playbook for production
[group('configuration')]
ansible-prod:
  cd ansible && ansible-playbook -i inventory/production.yml main.yml

# Run Ansible playbook for staging with specific tags
[group('configuration')]
ansible-staging-tags tags:
  cd ansible && ansible-playbook -i inventory/staging.yml main.yml --tags "{{tags}}"

# Run Ansible playbook for production with specific tags
[group('configuration')]
ansible-prod-tags tags:
  cd ansible && ansible-playbook -i inventory/production.yml main.yml --tags "{{tags}}"

# Check Ansible connectivity to staging
[group('configuration')]
ansible-ping-staging:
  cd ansible && ansible -i inventory/staging.yml all -m ping

# Check Ansible connectivity to production
[group('configuration')]
ansible-ping-prod:
  cd ansible && ansible -i inventory/production.yml all -m ping

# ===== DEPLOYMENT (KAMAL) =====

# Setup staging environment (first deployment)
[group('deployment')]
kamal-setup-staging:
  kamal setup -d staging

# Setup production environment (first deployment)
[group('deployment')]
kamal-setup-prod:
  kamal setup -d production

# Deploy to staging
[group('deployment')]
deploy-staging:
  kamal deploy -d staging

# Deploy to production
[group('deployment')]
deploy-prod:
  kamal deploy -d production

# View staging logs
[group('deployment')]
kamal-logs-staging:
  kamal app logs -d staging

# View production logs
[group('deployment')]
kamal-logs-prod:
  kamal app logs -d production

# Check staging server status
[group('deployment')]
status-staging:
  kamal app details -d staging

# Check production server status
[group('deployment')]
status-prod:
  kamal app details -d production

# Rollback staging deployment
[group('deployment')]
rollback-staging:
  kamal rollback -d staging

# Rollback production deployment
[group('deployment')]
rollback-prod:
  kamal rollback -d production

# Run command on staging
[group('deployment')]
kamal-run-staging cmd:
  kamal app exec -d staging '{{cmd}}'

# Run command on production
[group('deployment')]
kamal-run-prod cmd:
  kamal app exec -d production '{{cmd}}'

# ===== SSH ACCESS =====

# SSH to staging server
[group('access')]
ssh-staging:
  #!/usr/bin/env bash
  echo "Getting staging server IP..."
  cd terraform && [ -f .env ] && source .env && terraform output -raw staging_public_ip | xargs -I {} ssh root@{}

# SSH to production app server
[group('access')]
ssh-prod-app:
  #!/usr/bin/env bash
  echo "Getting production app server IP..."
  cd terraform && [ -f .env ] && source .env && terraform output -raw prod_app_public_ip | xargs -I {} ssh root@{}

# SSH to production database server
[group('access')]
ssh-prod-db:
  #!/usr/bin/env bash
  echo "Getting production database server IP..."
  cd terraform && [ -f .env ] && source .env && terraform output -raw prod_db_public_ip | xargs -I {} ssh root@{}

# ===== QUICK START =====

# Complete staging setup from scratch
[group('quick-start')]
setup-staging:
  @echo "Setting up staging infrastructure..."
  @just tf-init-staging
  @just tf-apply-staging
  @just tf-inventory-staging
  @echo "Configuring servers..."
  @just ansible-staging
  @echo "Setting up Kamal..."
  @just kamal-setup-staging
  @echo "Staging setup complete!"

# Complete production setup from scratch
[group('quick-start')]
setup-prod:
  @echo "Setting up production infrastructure..."
  @just tf-init-prod
  @just tf-apply-prod
  @just tf-inventory-prod
  @echo "Configuring servers..."
  @just ansible-prod
  @echo "Setting up Kamal..."
  @just kamal-setup-prod
  @echo "Production setup complete!"

# ===== MAINTENANCE =====

# Update staging servers (run apt update/upgrade)
[group('maintenance')]
update-staging:
  cd ansible && ansible -i inventory/staging.yml all -m apt -a "update_cache=yes upgrade=dist" --become

# Update production servers (run apt update/upgrade)
[group('maintenance')]
update-prod:
  cd ansible && ansible -i inventory/production.yml all -m apt -a "update_cache=yes upgrade=dist" --become

# Reboot staging servers
[group('maintenance')]
reboot-staging:
  cd ansible && ansible -i inventory/staging.yml all -m reboot --become

# Reboot production servers
[group('maintenance')]
reboot-prod:
  cd ansible && ansible -i inventory/production.yml all -m reboot --become

# ===== MONITORING =====

# Open Grafana for staging
[group('monitoring')]
grafana-staging:
  @echo "Opening Grafana for staging..."
  @cd terraform && [ -f .env ] && source .env && open "http://$(terraform output -raw staging_public_ip):3000" || xdg-open "http://$(terraform output -raw staging_public_ip):3000"

# Open Grafana for production
[group('monitoring')]
grafana-prod:
  @echo "Opening Grafana for production..."
  @cd terraform && [ -f .env ] && source .env && open "http://$(terraform output -raw prod_app_public_ip):3000" || xdg-open "http://$(terraform output -raw prod_app_public_ip):3000"

# Open Prometheus for staging
[group('monitoring')]
prometheus-staging:
  @echo "Opening Prometheus for staging..."
  @cd terraform && [ -f .env ] && source .env && open "http://$(terraform output -raw staging_public_ip):9090" || xdg-open "http://$(terraform output -raw staging_public_ip):9090"

# Open Prometheus for production
[group('monitoring')]
prometheus-prod:
  @echo "Opening Prometheus for production..."
  @cd terraform && [ -f .env ] && source .env && open "http://$(terraform output -raw prod_app_public_ip):9090" || xdg-open "http://$(terraform output -raw prod_app_public_ip):9090"