# Default Terraform variables
# Copy this file to terraform.staging.tfvars and terraform.production.tfvars
# and customize for each environment

project_name        = "myapp"
location           = "nbg1"  # Nuremberg, Germany
ssh_key_name       = "default"  # Your SSH key name in Hetzner Cloud
monitoring_enabled = true