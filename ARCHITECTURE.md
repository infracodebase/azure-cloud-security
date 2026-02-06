# Azure Secure Architecture - Remediated Infrastructure

## Overview

This architecture diagram represents the **secure, remediated** Azure infrastructure that addresses all CRITICAL and HIGH severity vulnerabilities identified in the security assessment. The design implements a zero-trust architecture with private networking, encryption at rest and in transit, and comprehensive security controls.

## Architecture Diagram

View the interactive diagram: [azure_secure_architecture.json](./azure_secure_architecture.json)

**Diagram Score:** 86/110 (78% - Good quality)

## Architecture Components

### Network Layer (10.0.0.0/16)

**Virtual Network**
- Address space: 10.0.0.0/16
- Region: East US 2
- Private DNS integration for PostgreSQL

**Subnets:**
1. **App Service Subnet (10.0.1.0/24)**
   - Delegated to Microsoft.Web/serverFarms
   - Hosts App Service with VNet integration
   - Outbound traffic stays within VNet

2. **Database Subnet (10.0.2.0/24)**
   - Delegated to Microsoft.DBforPostgreSQL/flexibleServers
   - Hosts PostgreSQL Flexible Server
   - No public network access

3. **Private Endpoint Subnet (10.0.3.0/24)**
   - Hosts private endpoints for Storage and Key Vault
   - Service endpoints enabled for Microsoft.Storage and Microsoft.KeyVault
   - Network policies disabled for private endpoints

### Compute Layer

**App Service (app-infracodebase-use2-dev)**
- SKU: Premium v3 (P1v3)
- Zone redundancy: Enabled
- VNet integration: Connected to App Service Subnet
- System-assigned managed identity: Enabled
- TLS: Minimum version 1.2
- Security features:
  - HTTPS-only enforced
  - FTP disabled
  - SCM site IP restrictions
  - Health check endpoint configured

### Data Layer

**PostgreSQL Flexible Server (psqlflxsvr-use2-infracodebase-dev)**
- Version: PostgreSQL 16
- SKU: General Purpose (Standard_D2ds_v4)
- High availability: Zone-redundant (Zones 1 & 2)
- Network: VNet-integrated (no public access)
- Authentication:
  - Azure AD authentication: Enabled
  - Password authentication: Enabled (for migration)
- Backup:
  - Retention: 35 days
  - Geo-redundant: Enabled
- Storage:
  - Capacity: 128 GB
  - Auto-grow: Enabled
- Security decorators:
  - Shield: Zone-Redundant HA
  - Identity: Azure AD Authentication

**Storage Account (stouse2icbdev)**
- Replication: Geo-Redundant Storage (GRS)
- Public network access: Disabled
- Blob public access: Disabled
- Shared key access: Disabled
- Infrastructure encryption: Enabled (double encryption)
- Authentication: Azure AD only
- Private endpoint: Blob service
- Soft delete: 90 days retention
- Versioning: Enabled
- Security decorators:
  - Shield: Public Access Disabled
  - Lock: Infrastructure Encryption

**Key Vault (kv-use2-icb-dev)**
- SKU: Standard
- Purge protection: Enabled
- Soft delete: 90 days retention
- Public network access: Disabled
- Authorization: RBAC only (no access policies)
- Private endpoint: Vault service
- Security decorators:
  - Shield: Purge Protection
  - Lock: RBAC Authorization

### Monitoring Layer

**Application Insights (appi-use2-infracodebase-dev)**
- Type: Web application
- Retention: 90 days
- Connected to: Log Analytics Workspace
- Collects: Application telemetry, performance metrics, exceptions

**Log Analytics Workspace (log-use2-infracodebase-dev)**
- SKU: Pay-as-you-go (PerGB2018)
- Retention: 90 days
- Aggregates: Application logs, diagnostic logs, metrics

**Private DNS Zone**
- Zone: infracodebase-dev.postgres.database.azure.com
- Purpose: DNS resolution for PostgreSQL private endpoint
- Linked to: Virtual Network

## Security Controls

### Network Security

✅ **Zero Public Exposure**
- Storage Account: Private endpoint only
- Key Vault: Private endpoint only
- PostgreSQL: VNet-integrated, no public access
- App Service: VNet-integrated for outbound traffic

✅ **Network Segmentation**
- Separate subnets for compute, data, and private endpoints
- Delegated subnets for service-specific isolation
- Service endpoints for trusted Azure services

✅ **Private Connectivity**
- Private Link connections for Storage and Key Vault
- VNet integration for App Service and PostgreSQL
- Private DNS zones for name resolution

### Identity & Access

✅ **Managed Identities**
- App Service uses system-assigned managed identity
- No application credentials stored in code
- RBAC-based access to Key Vault and Storage

✅ **Authentication**
- Azure AD authentication enabled on PostgreSQL
- RBAC authorization on Key Vault (no access policies)
- OAuth authentication default for Storage Account

✅ **Least Privilege**
- Shared key access disabled on Storage Account
- Specific RBAC roles assigned per service
- No overly permissive access policies

### Data Protection

✅ **Encryption at Rest**
- Storage: Infrastructure encryption (double encryption)
- PostgreSQL: System-managed encryption
- Key Vault: Azure-managed keys

✅ **Encryption in Transit**
- TLS 1.2 minimum on App Service
- HTTPS-only enforced
- Private Link connections encrypted

✅ **Data Resilience**
- Storage: Geo-redundant replication
- PostgreSQL: Geo-redundant backups (35 days)
- Soft delete: 90 days retention on Key Vault and Storage

### Availability & Reliability

✅ **High Availability**
- App Service: Zone-redundant deployment
- PostgreSQL: Zone-redundant HA (active-standby)
- Storage: GRS replication to secondary region

✅ **Backup & Recovery**
- PostgreSQL: Automated daily backups, 35-day retention
- Storage: Blob versioning and soft delete
- Key Vault: Soft delete with purge protection

✅ **Auto-Scaling**
- PostgreSQL: Auto-grow storage enabled
- App Service: Manual scaling configured (can enable autoscale)

### Monitoring & Compliance

✅ **Comprehensive Logging**
- Application Insights: Real-time telemetry
- Log Analytics: Centralized log aggregation
- Diagnostic settings: Enabled on all resources

✅ **Audit Trail**
- Key Vault: Audit events logged
- PostgreSQL: Connection logging enabled
- Storage: Change feed enabled

✅ **Resource Protection**
- Management locks: Applied to critical resources
- Purge protection: Enabled on Key Vault
- Cannot delete without removing locks

## Data Flow

### User Request Flow
1. User → HTTPS → App Service (public endpoint)
2. App Service (VNet-integrated) → PostgreSQL (private subnet)
3. App Service (VNet-integrated) → Storage Private Endpoint → Storage Account
4. App Service (VNet-integrated) → Key Vault Private Endpoint → Key Vault

### Monitoring Flow
1. App Service → Application Insights (telemetry)
2. Application Insights → Log Analytics Workspace (aggregation)
3. All resources → Log Analytics (diagnostic logs)

### DNS Resolution Flow
1. PostgreSQL queries → Private DNS Zone
2. Private DNS Zone → Returns private IP address
3. Connection established via private network

## Security Improvements Summary

| Component | Before | After |
|-----------|--------|-------|
| **Storage** | Public access, shared keys | Private endpoint, Azure AD only, double encryption |
| **Key Vault** | Public access, no purge protection | Private endpoint, purge protection, RBAC |
| **PostgreSQL** | Public access, password-only | VNet-integrated, Azure AD auth, zone-redundant HA |
| **App Service** | No minimum TLS, no VNet integration | TLS 1.2, VNet-integrated, managed identity |
| **Network** | None | VNet with delegated subnets, private endpoints, DNS zones |

## Compliance Status

### SOC 2 Trust Services Criteria

✅ **Security (CC6.1)** - Logical access controls via private networking and RBAC
✅ **Confidentiality (CC7.2)** - Infrastructure encryption and private connectivity
✅ **Availability (CC9.1)** - High availability, geo-redundancy, automated backups
✅ **Processing Integrity (CC10.2)** - Audit logging and monitoring enabled
✅ **Privacy (P4.1)** - No public data exposure, encryption enforced

### Azure Well-Architected Framework

✅ **Security Pillar** - Zero-trust, private networking, encryption, least privilege
✅ **Reliability Pillar** - Zone redundancy, geo-replication, backup/recovery
✅ **Operational Excellence** - Centralized monitoring, diagnostic logging, resource locks
✅ **Performance Efficiency** - Premium SKUs, zone redundancy, auto-scaling
✅ **Cost Optimization** - Right-sized resources, geo-redundancy for critical data only

## Deployment Notes

### Prerequisites
1. Azure subscription with sufficient quota
2. Terraform or Bicep CLI installed
3. Azure CLI authenticated
4. Service principal or user with Contributor role

### Deployment Order
1. Virtual Network and subnets (network isolation)
2. Private DNS zones (name resolution)
3. Storage Account with private endpoint
4. Key Vault with private endpoint
5. Log Analytics and Application Insights
6. PostgreSQL Flexible Server (VNet-integrated)
7. App Service with VNet integration
8. Configure managed identity RBAC permissions
9. Apply management locks

### Post-Deployment
1. Verify private endpoint connections
2. Test DNS resolution for PostgreSQL
3. Assign RBAC roles for managed identity
4. Configure application settings in App Service
5. Validate monitoring data flow
6. Test application connectivity

## Architecture Patterns

This architecture implements several Azure best practices:

1. **Hub-Spoke Pattern** (simplified single VNet)
2. **Zero Trust Network** (private endpoints, no public access)
3. **Defense in Depth** (multiple security layers)
4. **Infrastructure as Code** (Terraform/Bicep)
5. **Monitoring & Observability** (centralized logging)

## Legend

- **Green edges**: User-facing traffic (HTTPS)
- **Blue edges**: Internal private traffic
- **Purple edges**: Private Link connections

**Decorators:**
- 🛡️ Shield: Security features (HA, purge protection, access controls)
- 🔒 Lock: Encryption and RBAC
- 👤 Identity: Managed identity or Azure AD authentication

---

**Document Version:** 1.0
**Last Updated:** 2026-02-05
**Architecture Score:** 86/110 (Good - production ready)
