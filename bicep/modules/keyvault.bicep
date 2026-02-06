// Key Vault with purge protection and private endpoint
// Fixes: Purge protection enabled, public access disabled, private endpoint, RBAC authorization

param location string
param namingPrefix string
param tags object
param subnetId string
param enablePurgeProtection bool = true
param softDeleteRetentionDays int = 90

var keyVaultName = 'kv-${namingPrefix}'

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }

    // SECURITY FIX: Enable purge protection
    enablePurgeProtection: enablePurgeProtection

    // Enable soft delete with 90-day retention
    enableSoftDelete: true
    softDeleteRetentionInDays: softDeleteRetentionDays

    // SECURITY FIX: Disable public network access
    publicNetworkAccess: 'Disabled'

    // Use RBAC for access control
    enableRbacAuthorization: true

    // Disable legacy access policies
    accessPolicies: []

    // Network ACLs - deny by default
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      virtualNetworkRules: [
        {
          id: subnetId
          ignoreMissingVnetServiceEndpoint: false
        }
      ]
    }

    // Enabled for deployment scenarios
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
  }
}

// Private endpoint for Key Vault
resource privateEndpoint 'Microsoft.Network/privateEndpoints@2023-05-01' = {
  name: 'pe-${keyVaultName}'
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
          privateLinkServiceId: keyVault.id
          groupIds: [
            'vault'
          ]
        }
      }
    ]
  }
}

output keyVaultId string = keyVault.id
output keyVaultName string = keyVault.name
output keyVaultUri string = keyVault.properties.vaultUri
