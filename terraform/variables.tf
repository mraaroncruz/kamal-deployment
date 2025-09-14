variable "hcloud_token" {
  description = "Hetzner Cloud API token"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment (staging or production)"
  type        = string
  validation {
    condition     = contains(["staging", "production"], var.environment)
    error_message = "Environment must be either 'staging' or 'production'."
  }
}

variable "location" {
  description = "Hetzner Cloud location"
  type        = string
  default     = "nbg1"
}

variable "ssh_key_name" {
  description = "SSH key name in Hetzner Cloud"
  type        = string
  default     = "default"
}

variable "app_server_type" {
  description = "Server type for production application server"
  type        = string
  default     = "cx32"  # 4 vCPU, 8GB RAM
}

variable "db_server_type" {
  description = "Server type for production database server"
  type        = string
  default     = "cx22"  # 2 vCPU, 4GB RAM
}

variable "staging_server_type" {
  description = "Server type for staging (combined app+db)"
  type        = string
  default     = "cx32"  # 4 vCPU, 8GB RAM
}

variable "monitoring_enabled" {
  description = "Enable Prometheus and Grafana monitoring"
  type        = bool
  default     = true
}