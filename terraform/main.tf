# Secure Azure Infrastructure - Remediated Configuration
# Implements SOC 2 compliance and Azure Well-Architected Framework security principles

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.58"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }

    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}

# Local values for naming and tagging
locals {
  naming_prefix = "${var.app_name}-${var.environment}"

  common_tags = {
    Environment      = var.environment
    App              = var.app_name
    Creator          = "Terraform"
    ManagedBy        = "Infrastructure-as-Code"
    SecurityBaseline = "SOC2-Compliant"
  }
}

# Data source for current client
data "azurerm_client_config" "current" {}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-${local.naming_prefix}"
  location = var.location
  tags     = local.common_tags
}

# Virtual Network with private subnets
module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  naming_prefix       = local.naming_prefix
  tags                = local.common_tags
}

# Storage Account with security hardening
module "storage" {
  source = "./modules/storage"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  naming_prefix       = local.naming_prefix
  tags                = local.common_tags
  subnet_id           = module.network.storage_subnet_id
}

# Key Vault with purge protection and private endpoint
module "key_vault" {
  source = "./modules/key_vault"

  resource_group_name        = azurerm_resource_group.main.name
  location                   = azurerm_resource_group.main.location
  naming_prefix              = local.naming_prefix
  tags                       = local.common_tags
  subnet_id                  = module.network.storage_subnet_id
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  enable_purge_protection    = var.enable_purge_protection
  soft_delete_retention_days = var.key_vault_soft_delete_retention_days
}

# PostgreSQL Flexible Server with Azure AD auth and private networking
module "postgresql" {
  source = "./modules/postgresql"

  resource_group_name         = azurerm_resource_group.main.name
  location                    = azurerm_resource_group.main.location
  naming_prefix               = local.naming_prefix
  tags                        = local.common_tags
  admin_login                 = var.postgres_admin_login
  admin_password              = var.postgres_admin_password
  subnet_id                   = module.network.database_subnet_id
  private_dns_zone_id         = module.network.postgres_dns_zone_id
  enable_high_availability    = var.enable_high_availability
  enable_geo_redundant_backup = var.enable_geo_redundant_backup
  tenant_id                   = data.azurerm_client_config.current.tenant_id
}

# Log Analytics and Application Insights
module "monitoring" {
  source = "./modules/monitoring"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  naming_prefix       = local.naming_prefix
  tags                = local.common_tags
}

# App Service with managed identity and VNet integration
module "app_service" {
  source = "./modules/app_service"

  resource_group_name                    = azurerm_resource_group.main.name
  location                               = azurerm_resource_group.main.location
  naming_prefix                          = local.naming_prefix
  tags                                   = local.common_tags
  subnet_id                              = module.network.app_service_subnet_id
  key_vault_id                           = module.key_vault.key_vault_id
  application_insights_connection_string = module.monitoring.application_insights_connection_string
  min_tls_version                        = var.min_tls_version
}

# Resource locks to prevent accidental deletion
resource "azurerm_management_lock" "storage_lock" {
  name       = "storage-lock"
  scope      = module.storage.storage_account_id
  lock_level = "CanNotDelete"
  notes      = "Prevent accidental deletion of critical storage account"
}

resource "azurerm_management_lock" "keyvault_lock" {
  name       = "keyvault-lock"
  scope      = module.key_vault.key_vault_id
  lock_level = "CanNotDelete"
  notes      = "Prevent accidental deletion of Key Vault"
}

resource "azurerm_management_lock" "postgres_lock" {
  name       = "postgres-lock"
  scope      = module.postgresql.postgresql_server_id
  lock_level = "CanNotDelete"
  notes      = "Prevent accidental deletion of database"
}
