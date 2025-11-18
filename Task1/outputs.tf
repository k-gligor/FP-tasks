#
# Terraform Outputs Configuration
# Exposes important resource attributes after provisioning
#

# -----------------------------------------------------------------------------
# RESOURCE GROUP OUTPUTS
# -----------------------------------------------------------------------------

output "resource_group_id" {
  description = "The ID of the Resource Group"
  value       = azurerm_resource_group.sre_challenge.id
}

output "resource_group_name" {
  description = "The name of the Resource Group"
  value       = azurerm_resource_group.sre_challenge.name
}

output "resource_group_location" {
  description = "The location of the Resource Group"
  value       = azurerm_resource_group.sre_challenge.location
}

# -----------------------------------------------------------------------------
# STORAGE ACCOUNT OUTPUTS (REQUIRED)
# -----------------------------------------------------------------------------

output "storage_account_id" {
  description = "The ID of the Storage Account"
  value       = azurerm_storage_account.sre_challenge.id
}

output "storage_account_name" {
  description = "The name of the Storage Account"
  value       = azurerm_storage_account.sre_challenge.name
}

output "storage_account_primary_access_key" {
  description = "The primary access key for the Storage Account"
  value       = azurerm_storage_account.sre_challenge.primary_access_key
  sensitive   = true
}

output "storage_account_secondary_access_key" {
  description = "The secondary access key for the Storage Account"
  value       = azurerm_storage_account.sre_challenge.secondary_access_key
  sensitive   = true
}

output "storage_account_primary_connection_string" {
  description = "The primary connection string for the Storage Account"
  value       = azurerm_storage_account.sre_challenge.primary_connection_string
  sensitive   = true
}

output "storage_account_secondary_connection_string" {
  description = "The secondary connection string for the Storage Account"
  value       = azurerm_storage_account.sre_challenge.secondary_connection_string
  sensitive   = true
}

# -----------------------------------------------------------------------------
# STORAGE ACCOUNT - BLOB SERVICE ENDPOINTS
# -----------------------------------------------------------------------------

output "storage_account_primary_blob_endpoint" {
  description = "The primary blob service endpoint"
  value       = azurerm_storage_account.sre_challenge.primary_blob_endpoint
}

output "storage_account_secondary_blob_endpoint" {
  description = "The secondary blob service endpoint"
  value       = azurerm_storage_account.sre_challenge.secondary_blob_endpoint
}

# -----------------------------------------------------------------------------
# STORAGE CONTAINER OUTPUTS (REQUIRED)
# -----------------------------------------------------------------------------

output "container_id" {
  description = "The ID of the Storage Container"
  value       = azurerm_storage_container.sre.id
}

output "container_name" {
  description = "The name of the Storage Container"
  value       = azurerm_storage_container.sre.name
}

# -----------------------------------------------------------------------------
# ADDITIONAL USEFUL OUTPUTS
# -----------------------------------------------------------------------------

output "storage_account_tier" {
  description = "The tier of the Storage Account"
  value       = azurerm_storage_account.sre_challenge.account_tier
}

output "storage_account_replication_type" {
  description = "The replication type of the Storage Account"
  value       = azurerm_storage_account.sre_challenge.account_replication_type
}

output "storage_account_access_tier" {
  description = "The access tier of the Storage Account"
  value       = azurerm_storage_account.sre_challenge.access_tier
}

# -----------------------------------------------------------------------------
# SUMMARY OUTPUT
# -----------------------------------------------------------------------------

output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    resource_group_name  = azurerm_resource_group.sre_challenge.name
    storage_account_name = azurerm_storage_account.sre_challenge.name
    container_name       = azurerm_storage_container.sre.name
    location             = azurerm_resource_group.sre_challenge.location
    sku                  = "${azurerm_storage_account.sre_challenge.account_tier}_${azurerm_storage_account.sre_challenge.account_replication_type}"
    access_tier          = azurerm_storage_account.sre_challenge.access_tier
  }
}

# -----------------------------------------------------------------------------
# NOTES FOR OUTPUTS
# -----------------------------------------------------------------------------
# 
# Sensitive outputs (access keys, connection strings) are marked as sensitive
# and will not be displayed in the console output by default.
#
# To view sensitive outputs after planning/applying:
#   terraform output storage_account_primary_access_key
#   terraform output storage_account_primary_connection_string
#
# To export all outputs to a file:
#   terraform output -json > outputs.json
#
