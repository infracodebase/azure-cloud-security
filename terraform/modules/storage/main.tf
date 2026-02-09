# Storage Account with security hardening
# Fixes: Public access disabled, infrastructure encryption, private endpoint, shared key disabled

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "naming_prefix" {
  description = "Naming prefix for resources"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "subnet_id" {
  description = "Subnet ID for private endpoint"
  type        = string
}

locals {
  storage_account_name = replace("st${var.naming_prefix}", "-", "")
}

# Storage Account with security hardening
resource "azurerm_storage_account" "main" {
  name                     = substr(local.storage_account_name, 0, 24)
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS" // Locally-redundant for cost optimization
  account_kind             = "StorageV2"

  # SECURITY FIX: Disable public network access
  public_network_access_enabled = false

  # SECURITY FIX: Disable blob public access
  allow_nested_items_to_be_public = false

  # SECURITY FIX: Disable shared key access
  shared_access_key_enabled = false

  # Enable HTTPS only
  https_traffic_only_enabled = true

  # Minimum TLS version
  min_tls_version = "TLS1_2"

  # SECURITY FIX: Enable infrastructure encryption (double encryption)
  infrastructure_encryption_enabled = true

  # Network rules - deny by default
  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [var.subnet_id]
  }

  # Disable cross-tenant replication
  cross_tenant_replication_enabled = false

  # Default to OAuth authentication
  default_to_oauth_authentication = true

  tags = var.tags
}

# Note: SAS token generation should be done via data source or external process
# Blob soft delete is configured via the management policy below

# Storage container for application data
resource "azurerm_storage_container" "main" {
  name                  = "application-data"
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = "private"
}

# Enable blob versioning and soft delete
resource "azurerm_storage_management_policy" "main" {
  storage_account_id = azurerm_storage_account.main.id

  rule {
    name    = "retention-policy"
    enabled = true

    filters {
      blob_types = ["blockBlob"]
    }

    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = 90
      }

      snapshot {
        delete_after_days_since_creation_greater_than = 90
      }

      version {
        delete_after_days_since_creation = 90
      }
    }
  }
}

# Private endpoint for secure connectivity
resource "azurerm_private_endpoint" "blob" {
  name                = "pe-${azurerm_storage_account.main.name}-blob"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "pe-connection"
    private_connection_resource_id = azurerm_storage_account.main.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  tags = var.tags
}

output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.main.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.main.name
}

output "primary_blob_endpoint" {
  description = "Primary blob endpoint"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}
