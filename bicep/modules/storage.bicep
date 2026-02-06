// Storage Account with security hardening
// Fixes: Public access disabled, infrastructure encryption, private endpoint, shared key disabled

param location string
param namingPrefix string
param tags object
param subnetId string

var storageAccountName = replace('st${namingPrefix}', '-', '')

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  tags: tags
  kind: 'StorageV2'
  sku: {
    name: 'Standard_GRS' // Geo-redundant for disaster recovery
  }
  properties: {
    // SECURITY FIX: Disable public network access
    publicNetworkAccess: 'Disabled'

    // SECURITY FIX: Disable blob public access
    allowBlobPublicAccess: false

    // SECURITY FIX: Disable shared key access
    allowSharedKeyAccess: false

    // Enable HTTPS only
    supportsHttpsTrafficOnly: true

    // Minimum TLS version
    minimumTlsVersion: 'TLS1_2'

    // SECURITY FIX: Enable infrastructure encryption (double encryption)
    encryption: {
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
        queue: {
          enabled: true
          keyType: 'Account'
        }
        table: {
          enabled: true
          keyType: 'Account'
        }
      }
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: true
    }

    // Network rules - deny by default
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      virtualNetworkRules: [
        {
          id: subnetId
          action: 'Allow'
        }
      ]
    }

    // Disable cross-tenant replication
    allowCrossTenantReplication: false

    // Default to OAuth authentication
    defaultToOAuthAuthentication: true
  }
}

// Enable blob soft delete for data protection
resource blobServices 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 90
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: 90
    }
    isVersioningEnabled: true
    changeFeed: {
      enabled: true
      retentionInDays: 90
    }
  }
}

// Private endpoint for secure connectivity
resource privateEndpoint 'Microsoft.Network/privateEndpoints@2023-05-01' = {
  name: 'pe-${storageAccountName}-blob'
  location: location
  tags: tags
  properties: {
    subnet: {
      id: subnetId
    }
    privateLinkServiceConnections: [
      {
        name: 'pe-connection'
        properties: {
          privateLinkServiceId: storageAccount.id
          groupIds: [
            'blob'
          ]
        }
      }
    ]
  }
}

output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name
output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob
