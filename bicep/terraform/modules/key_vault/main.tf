# Key Vault with purge protection - SECURITY FIX

variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "naming_prefix" { type = string }
variable "tags" { type = map(string) }
variable "subnet_id" { type = string }
variable "tenant_id" { type = string }
variable "enable_purge_protection" { type = bool }
variable "soft_delete_retention_days" { type = number }

resource "azurerm_key_vault" "main" {
  name                          = "kv-${var.naming_prefix}"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = "standard"
  purge_protection_enabled      = var.enable_purge_protection
  soft_delete_retention_days    = var.soft_delete_retention_days
  public_network_access_enabled = false
  rbac_authorization_enabled    = true

  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = [var.subnet_id]
  }
  tags = var.tags
}

output "key_vault_id" { value = azurerm_key_vault.main.id }
output "key_vault_name" { value = azurerm_key_vault.main.name }
output "key_vault_uri" { value = azurerm_key_vault.main.vault_uri }
