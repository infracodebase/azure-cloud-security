# Input variables for secure Azure infrastructure

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "infracodebase"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus2"
}

variable "postgres_admin_login" {
  description = "Administrator login for PostgreSQL"
  type        = string
  sensitive   = true
}

variable "postgres_admin_password" {
  description = "Administrator password for PostgreSQL"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.postgres_admin_password) >= 12
    error_message = "Password must be at least 12 characters long."
  }
}

variable "enable_high_availability" {
  description = "Enable zone-redundant high availability for PostgreSQL"
  type        = bool
  default     = true
}

variable "enable_geo_redundant_backup" {
  description = "Enable geo-redundant backups"
  type        = bool
  default     = true
}

variable "enable_purge_protection" {
  description = "Enable purge protection for Key Vault"
  type        = bool
  default     = true
}

variable "key_vault_soft_delete_retention_days" {
  description = "Soft delete retention period in days for Key Vault"
  type        = number
  default     = 90

  validation {
    condition     = var.key_vault_soft_delete_retention_days >= 7 && var.key_vault_soft_delete_retention_days <= 90
    error_message = "Retention days must be between 7 and 90."
  }
}

variable "min_tls_version" {
  description = "Minimum TLS version for App Service"
  type        = string
  default     = "1.2"

  validation {
    condition     = contains(["1.2", "1.3"], var.min_tls_version)
    error_message = "TLS version must be 1.2 or 1.3."
  }
}
