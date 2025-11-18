variable "subscription_id" {
  default = "xxxx"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "sre-challenge-flaschenpost"

  validation {
    condition     = can(regex("^[a-zA-Z0-9-_().]{1,90}$", var.resource_group_name))
    error_message = "Resource group name must be 1-90 characters long and contain only alphanumeric, hyphens, underscores, parentheses, and periods."
  }
}

variable "storage_account_name" {
  description = "Name of the Azure Storage Account (must be globally unique, 3-24 lowercase alphanumeric characters)"
  type        = string
  default     = "srechallengefp2024"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must be 3-24 characters long and contain only lowercase letters and numbers."
  }
}

variable "container_name" {
  description = "Name of the storage container"
  type        = string
  default     = "sre"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,63}$", var.container_name))
    error_message = "Container name must be 3-63 characters long, lowercase alphanumeric and hyphens only."
  }
}

variable "location" {
  description = "Azure region where resources will be created"
  type        = string
  default     = "westeurope"

  validation {
    condition     = contains(["westeurope"], var.location)
    error_message = "Location must be a valid Azure region. Requirement is to use only westeurop."
  }
}

# -----------------------------------------------------------------------------
# STORAGE ACCOUNT CONFIGURATION
# -----------------------------------------------------------------------------

variable "account_tier" {
  description = "Storage Account tier (Standard or Premium)"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "Account tier must be either Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "Storage Account replication type"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "Valid replication types are: LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS."
  }
}

variable "access_tier" {
  description = "Access tier for blob storage (Hot or Cool)"
  type        = string
  default     = "Hot"

  validation {
    condition     = contains(["Hot", "Cool"], var.access_tier)
    error_message = "Access tier must be either Hot or Cool."
  }
}

variable "container_access_type" {
  description = "Container access level (private, blob, or container)"
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "blob", "container"], var.container_access_type)
    error_message = "Container access type must be private, blob, or container."
  }
}

# -----------------------------------------------------------------------------
# SECURITY AND NETWORK CONFIGURATION
# -----------------------------------------------------------------------------

variable "public_network_access_enabled" {
  description = "Allow public network access to storage account"
  type        = bool
  default     = true
}

variable "default_network_action" {
  description = "Default action for network rules (Allow or Deny)"
  type        = string
  default     = "Allow"

  validation {
    condition     = contains(["Allow", "Deny"], var.default_network_action)
    error_message = "Default network action must be either Allow or Deny."
  }
}

variable "allowed_ip_ranges" {
  description = "List of allowed IP ranges for storage account access"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# DATA PROTECTION CONFIGURATION
# -----------------------------------------------------------------------------

variable "enable_versioning" {
  description = "Enable blob versioning for data protection"
  type        = bool
  default     = false
}

variable "soft_delete_retention_days" {
  description = "Number of days to retain deleted blobs (soft delete)"
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 1 && var.soft_delete_retention_days <= 365
    error_message = "Soft delete retention must be between 1 and 365 days."
  }
}

# -----------------------------------------------------------------------------
# TAGS CONFIGURATION
# -----------------------------------------------------------------------------

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    department = "SRE"
    project    = "challenge"
  }
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

# -----------------------------------------------------------------------------
# OPTIONAL: ADVANCED CONFIGURATION
# -----------------------------------------------------------------------------

variable "enable_lifecycle_management" {
  description = "Enable storage lifecycle management policies"
  type        = bool
  default     = false
}

variable "enable_monitoring" {
  description = "Enable Azure Monitor diagnostics"
  type        = bool
  default     = false
}
