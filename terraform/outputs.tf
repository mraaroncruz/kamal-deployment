# Staging outputs
output "staging_public_ip" {
  value       = var.environment == "staging" && length(hcloud_server.staging) > 0 ? hcloud_server.staging[0].ipv4_address : null
  description = "Public IP address of the staging server"
}

output "staging_private_ip" {
  value       = var.environment == "staging" && length(hcloud_server_network.staging_network) > 0 ? hcloud_server_network.staging_network[0].ip : null
  description = "Private IP address of the staging server"
}

# Production outputs
output "prod_app_public_ip" {
  value       = var.environment == "production" && length(hcloud_server.prod_app) > 0 ? hcloud_server.prod_app[0].ipv4_address : null
  description = "Public IP address of the production app server"
}

output "prod_app_private_ip" {
  value       = var.environment == "production" && length(hcloud_server_network.prod_app_network) > 0 ? hcloud_server_network.prod_app_network[0].ip : null
  description = "Private IP address of the production app server"
}

output "prod_db_public_ip" {
  value       = var.environment == "production" && length(hcloud_server.prod_db) > 0 ? hcloud_server.prod_db[0].ipv4_address : null
  description = "Public IP address of the production database server"
}

output "prod_db_private_ip" {
  value       = var.environment == "production" && length(hcloud_server_network.prod_db_network) > 0 ? hcloud_server_network.prod_db_network[0].ip : null
  description = "Private IP address of the production database server"
}

# Network information
output "private_network_id" {
  value       = hcloud_network.private.id
  description = "ID of the private network"
}

output "private_network_ip_range" {
  value       = hcloud_network.private.ip_range
  description = "IP range of the private network"
}

# Project information
output "project_name" {
  value       = var.project_name
  description = "Project name"
}