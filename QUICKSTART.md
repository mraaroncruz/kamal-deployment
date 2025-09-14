# Quick Start Guide

Get your app deployed in under 30 minutes!

## Prerequisites Checklist

- [ ] Hetzner Cloud account with API token
- [ ] GitHub account with Personal Access Token (for container registry)
- [ ] Domain name pointed to your server IP
- [ ] SSH key added to Hetzner Cloud
- [ ] Docker installed locally
- [ ] Terraform, Ansible, and Kamal installed

## Step-by-Step Deployment

### 1. Clone and Setup (2 minutes)

```bash
# Clone your project
git clone https://github.com/yourusername/your-project.git
cd your-project

# Copy deployment files
cp -r path/to/kamal-deployment-starter/* .
```

### 2. Configure Secrets (5 minutes)

```bash
# Option A: Using 1Password (recommended)
./scripts/setup-1password-secrets.sh Development MyApp

# Option B: Manual setup
cd terraform
cp .env.example .env
# Edit .env with your Hetzner API token

cd ..
cp .kamal/secrets.example .kamal/secrets
# Edit .kamal/secrets with your values
```

### 3. Customize Configuration (5 minutes)

Update these files with your project details:

```bash
# Set your project name
sed -i 's/myapp/yourapp/g' terraform/terraform.default.tfvars

# Set your Docker image
sed -i 's|ghcr.io/yourusername/myapp|ghcr.io/yourusername/yourapp|g' config/deploy.yml

# Set your domain
sed -i 's/myapp.com/yourdomain.com/g' config/deploy.staging.yml
```

### 4. Deploy Infrastructure (10 minutes)

```bash
# Deploy staging infrastructure
just setup-staging
```

This single command will:
1. Initialize Terraform
2. Create your Hetzner server
3. Configure the server with Ansible
4. Setup Kamal for deployments

### 5. Deploy Your App (5 minutes)

```bash
# Deploy to staging
just deploy-staging

# Check the logs
just kamal-logs-staging
```

### 6. Access Your App

Your app is now live at:
- App: https://staging.yourdomain.com
- Grafana: http://your-server-ip:3000
- Prometheus: http://your-server-ip:9090

## Common Next Steps

### Add SSL Certificate

Kamal automatically handles SSL with Let's Encrypt. Just ensure:
1. Your domain points to the server IP
2. Port 80 and 443 are open (already configured)

### Deploy to Production

```bash
# Setup production infrastructure
just setup-prod

# Deploy to production
just deploy-prod
```

### Monitor Your App

```bash
# Open Grafana dashboard
just grafana-staging

# View application logs
just kamal-logs-staging
```

### Update Your App

```bash
# Make your code changes
git add .
git commit -m "Update feature X"
git push

# Deploy the update
just deploy-staging
```

## Troubleshooting

### Infrastructure Issues

```bash
# Check Terraform state
cd terraform
terraform show

# Retry Ansible configuration
just ansible-staging
```

### Deployment Issues

```bash
# Check container status
kamal app details -d staging

# View detailed logs
kamal app logs --tail 100 -d staging

# SSH to debug
just ssh-staging
docker ps
```

### Secret Issues

```bash
# Test 1Password connection
op item get MyApp --vault Development

# Verify secrets are loaded
source .kamal/secrets
echo $KAMAL_REGISTRY_PASSWORD
```

## Quick Commands Reference

```bash
just deploy-staging     # Deploy to staging
just ssh-staging       # SSH to staging server
just kamal-logs-staging # View logs
just status-staging    # Check deployment status
just rollback-staging  # Rollback deployment
```

## Need Help?

1. Check the [full README](README.md) for detailed documentation
2. Review the [Kamal documentation](https://kamal-deploy.org)
3. Check your server logs: `just ssh-staging` then `journalctl -xe`