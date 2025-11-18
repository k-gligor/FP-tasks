#
# Main Terraform Configuration for Azure Infrastructure
# Task 1: SRE Challenge - Flaschenpost Infrastructure
#
# This configuration provisions:
# - Azure Resource Group
# - Azure Storage Account
# - Azure Storage Container
#
# Author: SRE Challenge Solution
# Date: 2025-11-12
#

# -----------------------------------------------------------------------------
# TERRAFORM CONFIGURATION
# -----------------------------------------------------------------------------

terraform {
  # Specify minimum Terraform version
  required_version = "= 1.13.5"

  # Required provider configuration
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 4.53.0"
    }
  }

  # Backend configuration for state management
  # Using local backend as specified in requirements
  backend "local" {
    path = "terraform.tfstate"
  }
}

# -----------------------------------------------------------------------------
# PROVIDER CONFIGURATION
# -----------------------------------------------------------------------------

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {
    # Feature flags for provider behavior
    # Empty block enables all default features
  }
  subscription_id = var.subscription_id
}

# -----------------------------------------------------------------------------
# DATA SOURCES
# -----------------------------------------------------------------------------

# Get the current Azure client configuration
# Useful for determining subscription ID, tenant ID, etc.
data "azurerm_client_config" "current" {}

# -----------------------------------------------------------------------------
# RESOURCE GROUP
# -----------------------------------------------------------------------------

# Create the main resource group for the SRE challenge
resource "azurerm_resource_group" "sre_challenge" {
  # Resource group name as specified in requirements
  name = var.resource_group_name

  # Location for all resources (West Europe as per requirements)
  location = var.location

  # Tags for resource organization and cost tracking
  tags = merge(
    var.common_tags,
    {
      Purpose     = "SRE Challenge Infrastructure"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  )

  # Lifecycle rules for resource protection
  lifecycle {
    # Prevent accidental deletion of the resource group
    prevent_destroy = false # Set to true in production

    # Ignore changes to specific tags that might be added by Azure Policy
    ignore_changes = [
      tags["CreatedDate"],
      tags["CreatedBy"]
    ]
  }
}

# -----------------------------------------------------------------------------
# STORAGE ACCOUNT
# -----------------------------------------------------------------------------

# Create Azure Storage Account for blob storage
resource "azurerm_storage_account" "sre_challenge" {
  # Storage account name (must be globally unique, 3-24 lowercase alphanumeric)
  name = var.storage_account_name

  # Associate with the resource group created above
  resource_group_name = azurerm_resource_group.sre_challenge.name

  # Use the same location as the resource group
  location = azurerm_resource_group.sre_challenge.location

  # Storage account tier and replication type
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type

  # Storage account kind (StorageV2 is the latest general-purpose account)
  account_kind = "StorageV2"

  # Access tier for blob data
  access_tier = var.access_tier

  # Enable HTTPS only traffic for security
  https_traffic_only_enabled = true

  # Minimum TLS version for security compliance
  min_tls_version = "TLS1_2"

  # Allow or disallow public network access
  public_network_access_enabled = var.public_network_access_enabled

  # Infrastructure encryption for additional security layer
  infrastructure_encryption_enabled = false

  # Blob properties configuration
  blob_properties {
    # Enable versioning for blob data protection
    versioning_enabled = var.enable_versioning

    # Delete retention policy for soft delete
    delete_retention_policy {
      days = var.soft_delete_retention_days
    }

    # Container delete retention policy
    container_delete_retention_policy {
      days = var.soft_delete_retention_days
    }

    # Change feed for tracking blob changes
    change_feed_enabled = false
  }

  # Network rules for storage account access
  network_rules {
    default_action = var.default_network_action
    bypass         = ["AzureServices"]
    
    # IP rules can be added here if needed
    # ip_rules = var.allowed_ip_ranges
  }

  # Tags for resource identification and cost tracking
  tags = merge(
    var.common_tags,
    {
      Purpose     = "SRE Challenge Storage"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  )

  # Lifecycle rules
  lifecycle {
    # Prevent accidental deletion
    prevent_destroy = false # Set to true in production

    # Storage account names cannot be changed
    create_before_destroy = true

    # Ignore changes to tags that might be added by Azure
    ignore_changes = [
      tags["CreatedDate"],
      tags["CreatedBy"]
    ]
  }

  # Ensure resource group exists before creating storage account
  depends_on = [
    azurerm_resource_group.sre_challenge
  ]
}

# -----------------------------------------------------------------------------
# STORAGE CONTAINER
# -----------------------------------------------------------------------------

# Create a private blob container within the storage account
resource "azurerm_storage_container" "sre" {
  # Container name
  name = var.container_name

  # Reference to the storage account name
  storage_account_id = azurerm_storage_account.sre_challenge.id

  # Container access level
  # private: No anonymous access
  # blob: Anonymous read access for blobs only
  # container: Anonymous read access for containers and blobs
  container_access_type = var.container_access_type

  # Metadata for the container
  metadata = {
    purpose     = "SRE Challenge Container"
    managed_by  = "Terraform"
    environment = var.environment
  }

  # Ensure storage account is fully created before creating container
  depends_on = [
    azurerm_storage_account.sre_challenge
  ]
}

# -----------------------------------------------------------------------------
# OPTIONAL: MANAGEMENT POLICY
# -----------------------------------------------------------------------------

# Uncomment this resource to enable lifecycle management policies
# This helps with cost optimization by automatically moving or deleting old blobs

# resource "azurerm_storage_management_policy" "sre_challenge" {
#   storage_account_id = azurerm_storage_account.sre_challenge.id
#
#   rule {
#     name    = "archiveOldBlobs"
#     enabled = true
#     filters {
#       prefix_match = ["sre/"]
#       blob_types   = ["blockBlob"]
#     }
#     actions {
#       base_blob {
#         tier_to_cool_after_days_since_modification_greater_than    = 30
#         tier_to_archive_after_days_since_modification_greater_than = 90
#         delete_after_days_since_modification_greater_than          = 365
#       }
#     }
#   }
# }

# -----------------------------------------------------------------------------
# OUTPUTS
# -----------------------------------------------------------------------------
# Outputs are defined in outputs.tf for better organization
