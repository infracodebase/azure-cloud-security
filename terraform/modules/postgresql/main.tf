# PostgreSQL with HA and private networking - SECURITY FIX

variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "naming_prefix" { type = string }
variable "tags" { type = map(string) }
variable "admin_login" {
  type      = string
  sensitive = true
}

variable "admin_password" {
  type      = string
  sensitive = true
}
variable "subnet_id" { type = string }
variable "private_dns_zone_id" { type = string }
variable "enable_high_availability" { type = bool }
variable "enable_geo_redundant_backup" { type = bool }
variable "tenant_id" { type = string }

resource "azurerm_postgresql_flexible_server" "main" {
  name                         = "psql-${var.naming_prefix}"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  administrator_login          = var.admin_login
  administrator_password       = var.admin_password
  sku_name                     = "GP_Standard_D2ds_v4"
  storage_mb                   = 131072
  version                      = "16"
  zone                         = "1"
  delegated_subnet_id          = var.subnet_id
  private_dns_zone_id          = var.private_dns_zone_id
  backup_retention_days        = 14
  geo_redundant_backup_enabled = var.enable_geo_redundant_backup

  dynamic "high_availability" {
    for_each = var.enable_high_availability ? [1] : []
    content {
      mode                      = "ZoneRedundant"
      standby_availability_zone = "2"
    }
  }
  tags = var.tags
}

output "postgresql_server_id" { value = azurerm_postgresql_flexible_server.main.id }
output "postgresql_server_name" { value = azurerm_postgresql_flexible_server.main.name }
output "postgresql_fqdn" { value = azurerm_postgresql_flexible_server.main.fqdn }
