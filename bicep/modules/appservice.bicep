// App Service with managed identity, VNet integration, and TLS configuration
// Fixes: TLS 1.2 minimum, managed identity configured, IP restrictions, Key Vault references

param location string
param namingPrefix string
param tags object
param subnetId string
param keyVaultName string
param applicationInsightsKey string
param minTlsVersion string = '1.2'

var appServicePlanName = 'asp-${namingPrefix}'
var appServiceName = 'app-${namingPrefix}'

// App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: appServicePlanName
  location: location
  tags: tags
  sku: {
    name: 'P1v3' // Production tier with VNet integration support
    tier: 'PremiumV3'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    reserved: true
    zoneRedundant: true
  }
}

// App Service with security configuration
resource appService 'Microsoft.Web/sites@2023-01-01' = {
  name: appServiceName
  location: location
  tags: tags
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    clientAffinityEnabled: false

    // VNet integration for outbound traffic
    virtualNetworkSubnetId: subnetId

    siteConfig: {
      linuxFxVersion: 'DOCKER|ghcr.io/onwardplatforms/infracodebase:latest'

      // SECURITY FIX: Configure minimum TLS version
      minTlsVersion: minTlsVersion

      // Always on for production
      alwaysOn: true

      // HTTP 2.0 enabled
      http20Enabled: true

      // FTP disabled for security
      ftpsState: 'Disabled'

      // IP restrictions for management endpoints
      scmIpSecurityRestrictionsUseMain: false
      scmIpSecurityRestrictions: [
        {
          action: 'Deny'
          priority: 2147483647
          name: 'Deny all'
          description: 'Deny all access to SCM site'
        }
      ]

      // Application settings with Key Vault references
      appSettings: [
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: applicationInsightsKey
        }
        {
          name: 'DOCKER_REGISTRY_SERVER_URL'
          value: 'https://ghcr.io'
        }
        {
          name: 'WEBSITES_ENABLE_APP_SERVICE_STORAGE'
          value: 'false'
        }
        {
          name: 'WEBSITES_PORT'
          value: '3000'
        }
        // Key Vault reference for database connection
        {
          name: 'DATABASE_CONNECTION_STRING'
          value: '@Microsoft.KeyVault(SecretUri=https://${keyVaultName}.vault.azure.net/secrets/database-connection-string/)'
        }
        // Key Vault reference for storage account key
        {
          name: 'STORAGE_CONNECTION_STRING'
          value: '@Microsoft.KeyVault(SecretUri=https://${keyVaultName}.vault.azure.net/secrets/storage-connection-string/)'
        }
      ]

      // Health check path
      healthCheckPath: '/health'
    }
  }
}

// Diagnostic settings
resource diagnosticSettings 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'appservice-diagnostics'
  scope: appService
  properties: {
    logs: [
      {
        category: 'AppServiceHTTPLogs'
        enabled: true
      }
      {
        category: 'AppServiceConsoleLogs'
        enabled: true
      }
      {
        category: 'AppServiceAppLogs'
        enabled: true
      }
      {
        category: 'AppServicePlatformLogs'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

output appServiceId string = appService.id
output appServiceName string = appService.name
output principalId string = appService.identity.principalId
output defaultHostName string = appService.properties.defaultHostName
