# ==============================================================================
# NetBox Terraform Module
# ==============================================================================
#
# A reusable Terraform module for managing NetBox infrastructure,
# IP address management (IPAM), data centre infrastructure management
# (DCIM), virtualisation and organisational resources.
#
# Resources are defined in individual Terraform files by functional
# domain to improve maintainability and separation of concerns.
#
# Provider requirements are declared in versions.tf.
# Provider configuration is inherited from the calling root module.
# Input variables are declared in variables.tf.
# Resource outputs are declared in outputs.tf.
#
# ==============================================================================

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    netbox = {
      source  = "e-breuninger/netbox"
      version = ">= 6.0.0, < 7.0.0"
    }
  }
}
