# App Service with managed identity and TLS 1.2 - SECURITY FIX

variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "naming_prefix" { type = string }
variable "tags" { type = map(string) }
variable "subnet_id" { type = string }
variable "key_vault_id" { type = string }
variable "application_insights_connection_string" {
  type      = string
  sensitive = true
}
variable "min_tls_version" { type = string }

resource "azurerm_service_plan" "main" {
  name                   = "asp-${var.naming_prefix}"
  location               = var.location
  resource_group_name    = var.resource_group_name
  os_type                = "Linux"
  sku_name               = "P1v3"
  zone_balancing_enabled = true
  tags                   = var.tags
}

resource "azurerm_linux_web_app" "main" {
  name                      = "app-${var.naming_prefix}"
  location                  = var.location
  resource_group_name       = var.resource_group_name
  service_plan_id           = azurerm_service_plan.main.id
  https_only                = true
  virtual_network_subnet_id = var.subnet_id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on           = true
    minimum_tls_version = var.min_tls_version
    ftps_state          = "Disabled"
    http2_enabled       = true
    health_check_path   = "/health"

    application_stack {
      docker_image_name   = "ghcr.io/onwardplatforms/infracodebase:latest"
      docker_registry_url = "https://ghcr.io"
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.application_insights_connection_string
  }
  tags = var.tags
}

output "app_service_name" { value = azurerm_linux_web_app.main.name }
output "app_service_default_hostname" { value = azurerm_linux_web_app.main.default_hostname }
output "app_service_identity_principal_id" { value = azurerm_linux_web_app.main.identity[0].principal_id }
