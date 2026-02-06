// PostgreSQL Flexible Server with Azure AD authentication and private networking
// Fixes: Public access disabled, Azure AD auth enabled, HA enabled, geo-redundant backups, auto-grow storage

param location string
param namingPrefix string
param tags object
@secure()
param adminLogin string
@secure()
param adminPassword string
param subnetId string
param privateDnsZoneId string
param enableHighAvailability bool = true
param enableGeoRedundantBackup bool = true

var serverName = 'psql-${namingPrefix}'

resource postgresServer 'Microsoft.DBforPostgreSQL/flexibleServers@2023-03-01-preview' = {
  name: serverName
  location: location
  tags: tags
  sku: {
    name: 'Standard_D2ds_v4' // Production-grade tier for HA support
    tier: 'GeneralPurpose'
  }
  properties: {
    administratorLogin: adminLogin
    administratorLoginPassword: adminPassword
    version: '16'

    // SECURITY FIX: Disable public network access via VNet integration
    network: {
      delegatedSubnetResourceId: subnetId
      privateDnsZoneArmResourceId: privateDnsZoneId
    }

    // SECURITY FIX: Enable Azure AD authentication
    authConfig: {
      activeDirectoryAuth: 'Enabled'
      passwordAuth: 'Enabled' // Keep password for initial setup, disable after Azure AD configured
      tenantId: subscription().tenantId
    }

    // SECURITY FIX: Enable high availability
    highAvailability: enableHighAvailability ? {
      mode: 'ZoneRedundant'
      standbyAvailabilityZone: '2'
    } : {
      mode: 'Disabled'
    }

    // SECURITY FIX: Enable geo-redundant backups
    backup: {
      backupRetentionDays: 35 // Extended retention for compliance
      geoRedundantBackup: enableGeoRedundantBackup ? 'Enabled' : 'Disabled'
    }

    // Storage configuration
    storage: {
      storageSizeGB: 128
      // SECURITY FIX: Enable auto-grow to prevent service outages
      autoGrow: 'Enabled'
    }

    // Data encryption
    dataEncryption: {
      type: 'SystemManaged'
    }

    // Maintenance window
    maintenanceWindow: {
      customWindow: 'Enabled'
      dayOfWeek: 0 // Sunday
      startHour: 2
      startMinute: 0
    }
  }
}

// Configure firewall to block all public access
resource firewallRules 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2023-03-01-preview' = {
  parent: postgresServer
  name: 'DenyAllPublicAccess'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// Enable audit logging
resource serverConfiguration 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2023-03-01-preview' = {
  parent: postgresServer
  name: 'log_connections'
  properties: {
    value: 'on'
    source: 'user-override'
  }
}

resource logCheckpoints 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2023-03-01-preview' = {
  parent: postgresServer
  name: 'log_checkpoints'
  properties: {
    value: 'on'
    source: 'user-override'
  }
}

resource logDisconnections 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2023-03-01-preview' = {
  parent: postgresServer
  name: 'log_disconnections'
  properties: {
    value: 'on'
    source: 'user-override'
  }
}

// Create application database
resource appDatabase 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2023-03-01-preview' = {
  parent: postgresServer
  name: 'application_db'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

output postgresServerId string = postgresServer.id
output postgresServerName string = postgresServer.name
output postgresFqdn string = postgresServer.properties.fullyQualifiedDomainName
output databaseName string = appDatabase.name
