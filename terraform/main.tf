terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.49.1"
    }
  }
  required_version = ">= 1.0"
}

provider "hcloud" {
  token = var.hcloud_token
}

# Create the private network
resource "hcloud_network" "private" {
  name     = "${var.project_name}-private-network"
  ip_range = "10.0.0.0/16"
}

# Create a subnet for the private network
resource "hcloud_network_subnet" "private_subnet" {
  network_id   = hcloud_network.private.id
  type         = "server"
  network_zone = "eu-central"
  ip_range     = "10.0.1.0/24"
}

# ===== PRODUCTION ENVIRONMENT =====

# Production Database Server (with restricted access)
resource "hcloud_server" "prod_db" {
  count       = var.environment == "production" ? 1 : 0
  name        = "${var.project_name}-prod-db"
  server_type = var.db_server_type
  image       = "ubuntu-24.04"
  location    = var.location
  ssh_keys    = [var.ssh_key_name]

  labels = {
    environment = "production"
    role        = "database"
    project     = var.project_name
  }

  # Firewall will be attached separately
}

# Attach Production DB to private network
resource "hcloud_server_network" "prod_db_network" {
  count      = var.environment == "production" ? 1 : 0
  server_id  = hcloud_server.prod_db[0].id
  network_id = hcloud_network.private.id
  ip         = "10.0.1.10"  # Fixed private IP for database
}

# Production App Server
resource "hcloud_server" "prod_app" {
  count       = var.environment == "production" ? 1 : 0
  name        = "${var.project_name}-prod-app"
  server_type = var.app_server_type
  image       = "ubuntu-24.04"
  location    = var.location
  ssh_keys    = [var.ssh_key_name]

  labels = {
    environment = "production"
    role        = "application"
    project     = var.project_name
  }
}

# Attach Production App to private network
resource "hcloud_server_network" "prod_app_network" {
  count      = var.environment == "production" ? 1 : 0
  server_id  = hcloud_server.prod_app[0].id
  network_id = hcloud_network.private.id
  ip         = "10.0.1.20"  # Fixed private IP for app
}

# ===== STAGING ENVIRONMENT =====

# Staging Combined Server (App + DB)
resource "hcloud_server" "staging" {
  count       = var.environment == "staging" ? 1 : 0
  name        = "${var.project_name}-staging"
  server_type = var.staging_server_type
  image       = "ubuntu-24.04"
  location    = var.location
  ssh_keys    = [var.ssh_key_name]

  labels = {
    environment = "staging"
    role        = "combined"
    project     = var.project_name
  }
}

# Attach Staging to private network
resource "hcloud_server_network" "staging_network" {
  count      = var.environment == "staging" ? 1 : 0
  server_id  = hcloud_server.staging[0].id
  network_id = hcloud_network.private.id
  ip         = "10.0.1.30"  # Fixed private IP for staging
}

# ===== FIREWALLS =====

# Firewall for Production Database (SSH only)
resource "hcloud_firewall" "prod_db_firewall" {
  count = var.environment == "production" ? 1 : 0
  name  = "${var.project_name}-prod-db-firewall"

  # Allow SSH from anywhere (you might want to restrict this)
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # Allow PostgreSQL from private network only
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "5432"
    source_ips = [
      "10.0.1.0/24"
    ]
  }

  # Allow outbound traffic
  rule {
    direction = "out"
    protocol  = "tcp"
    port      = "any"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  rule {
    direction = "out"
    protocol  = "udp"
    port      = "any"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  rule {
    direction = "out"
    protocol  = "icmp"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }
}

# Attach firewall to production DB
resource "hcloud_firewall_attachment" "prod_db_firewall_attachment" {
  count       = var.environment == "production" ? 1 : 0
  firewall_id = hcloud_firewall.prod_db_firewall[0].id
  server_ids  = [hcloud_server.prod_db[0].id]
}

# Firewall for Application Servers
resource "hcloud_firewall" "app_firewall" {
  name = "${var.project_name}-${var.environment}-app-firewall"

  # Allow SSH
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # Allow HTTP
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "80"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # Allow HTTPS
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "443"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # Allow Prometheus metrics (from private network)
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "9090"
    source_ips = [
      "10.0.1.0/24"
    ]
  }

  # Allow Grafana (with authentication)
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "3000"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # Allow outbound traffic
  rule {
    direction = "out"
    protocol  = "tcp"
    port      = "any"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  rule {
    direction = "out"
    protocol  = "udp"
    port      = "any"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  rule {
    direction = "out"
    protocol  = "icmp"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }
}

# Attach firewall to appropriate servers
resource "hcloud_firewall_attachment" "app_firewall_attachment" {
  firewall_id = hcloud_firewall.app_firewall.id
  server_ids = concat(
    var.environment == "production" ? [hcloud_server.prod_app[0].id] : [],
    var.environment == "staging" ? [hcloud_server.staging[0].id] : []
  )
}