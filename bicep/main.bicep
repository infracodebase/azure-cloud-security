// Secure Azure Infrastructure - Remediated Configuration
// Implements SOC 2 compliance and Azure Well-Architected Framework security principles

targetScope = 'resourceGroup'

@description('Environment name (dev, staging, prod)')
param environment string = 'dev'

@description('Application name')
param appName string = 'infracodebase'

@description('Azure region for resources')
param location string = resourceGroup().location

@description('Administrator login for PostgreSQL')
@secure()
param postgresAdminLogin string

@description('Administrator password for PostgreSQL')
@secure()
param postgresAdminPassword string

@description('Allowed IP addresses for network access (CIDR format)')
param allowedIpRanges array = []

@description('Enable zone redundancy for high availability')
param enableZoneRedundancy bool = true

@description('Enable geo-redundant backups')
param enableGeoRedundantBackup bool = true

var namingPrefix = '${appName}-${environment}'
var tags = {
  Environment: environment
  App: appName
  Creator: 'Bicep'
  ManagedBy: 'Infrastructure-as-Code'
  SecurityBaseline: 'SOC2-Compliant'
}

// Virtual Network for private connectivity
module vnet './modules/network.bicep' = {
  name: 'vnet-deployment'
  params: {
    location: location
    namingPrefix: namingPrefix
    tags: tags
  }
}

// Storage Account with security hardening
module storage './modules/storage.bicep' = {
  name: 'storage-deployment'
  params: {
    location: location
    namingPrefix: namingPrefix
    tags: tags
    subnetId: vnet.outputs.storageSubnetId
  }
}

// Key Vault with purge protection and private endpoint
module keyVault './modules/keyvault.bicep' = {
  name: 'keyvault-deployment'
  params: {
    location: location
    namingPrefix: namingPrefix
    tags: tags
    subnetId: vnet.outputs.storageSubnetId
    enablePurgeProtection: true
    softDeleteRetentionDays: 90
  }
}

// PostgreSQL Flexible Server with Azure AD auth and private networking
module postgres './modules/postgres.bicep' = {
  name: 'postgres-deployment'
  params: {
    location: location
    namingPrefix: namingPrefix
    tags: tags
    adminLogin: postgresAdminLogin
    adminPassword: postgresAdminPassword
    subnetId: vnet.outputs.databaseSubnetId
    privateDnsZoneId: vnet.outputs.postgresDnsZoneId
    enableHighAvailability: enableZoneRedundancy
    enableGeoRedundantBackup: enableGeoRedundantBackup
  }
}

// Log Analytics Workspace for centralized logging
module logAnalytics './modules/monitoring.bicep' = {
  name: 'monitoring-deployment'
  params: {
    location: location
    namingPrefix: namingPrefix
    tags: tags
  }
}

// App Service with managed identity and VNet integration
module appService './modules/appservice.bicep' = {
  name: 'appservice-deployment'
  params: {
    location: location
    namingPrefix: namingPrefix
    tags: tags
    subnetId: vnet.outputs.appServiceSubnetId
    keyVaultName: keyVault.outputs.keyVaultName
    applicationInsightsKey: logAnalytics.outputs.applicationInsightsInstrumentationKey
    minTlsVersion: '1.2'
  }
}


// Diagnostic settings for all resources
module diagnostics './modules/diagnostics.bicep' = {
  name: 'diagnostics-deployment'
  params: {
    logAnalyticsWorkspaceId: logAnalytics.outputs.logAnalyticsWorkspaceId
    storageAccountId: storage.outputs.storageAccountId
    keyVaultName: keyVault.outputs.keyVaultName
    postgresServerName: postgres.outputs.postgresServerName
    appServiceName: appService.outputs.appServiceName
  }
}

// Resource locks to prevent accidental deletion
resource storageLock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: 'storage-lock'
  scope: resourceGroup()
  properties: {
    level: 'CanNotDelete'
    notes: 'Prevent accidental deletion of critical storage account'
  }
  dependsOn: [
    storage
  ]
}

resource keyVaultLock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: 'keyvault-lock'
  scope: resourceGroup()
  properties: {
    level: 'CanNotDelete'
    notes: 'Prevent accidental deletion of Key Vault'
  }
  dependsOn: [
    keyVault
  ]
}

resource postgresLock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: 'postgres-lock'
  scope: resourceGroup()
  properties: {
    level: 'CanNotDelete'
    notes: 'Prevent accidental deletion of database'
  }
  dependsOn: [
    postgres
  ]
}

output vnetId string = vnet.outputs.vnetId
output storageAccountName string = storage.outputs.storageAccountName
output keyVaultName string = keyVault.outputs.keyVaultName
output postgresServerName string = postgres.outputs.postgresServerName
output appServiceName string = appService.outputs.appServiceName
output appServicePrincipalId string = appService.outputs.principalId
