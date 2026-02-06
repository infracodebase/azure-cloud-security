# Azure Security Assessment Report

**Subscription:** development (3a083da7-77cd-484f-b1fa-cbd058e12c42)
**Assessment Date:** 2026-02-05
**Compliance Framework:** SOC 2, Azure Well-Architected Framework

---

## Executive Summary

This assessment identified **15 Azure resources** across **5 resource groups** with multiple **HIGH** and **CRITICAL** severity security vulnerabilities and misconfigurations that violate SOC 2 compliance requirements and Azure Well-Architected Framework security principles.

**Critical Findings:** 8
**High Severity:** 6
**Medium Severity:** 3

---

## Asset Inventory

### Resource Groups
1. **rg-use-shared-dev** (East US)
2. **rg-dx-b2c-use-dev** (United States)
3. **DefaultResourceGroup-EUS** (East US)
4. **NetworkWatcherRG** (East US)
5. **rg-use2-infracodebase-dev** (East US 2)

### Resources by Type

#### Storage Accounts (2)
- `stouseshareddev` (rg-use-shared-dev, Standard_LRS)
- `stouse2icbdev` (rg-use2-infracodebase-dev, Standard_LRS)

#### Key Vaults (2)
- `kv-use-shared-dev` (rg-use-shared-dev, Standard SKU)
- `kv-use2-icb-dev` (rg-use2-infracodebase-dev, Standard SKU)

#### PostgreSQL Flexible Servers (1)
- `psqlflxsvr-use2-infracodebase-dev` (rg-use2-infracodebase-dev, Standard_B1ms)

#### Web Apps (1)
- `app-infracodebase-use2-dev` (rg-use2-infracodebase-dev, Basic B2)

#### Azure AD B2C Directories (2)
- `onwardplatformsb2c.onmicrosoft.com` (PremiumP1)
- `infracodebase.onmicrosoft.com` (PremiumP1)

#### Monitoring & Observability (3)
- Log Analytics Workspaces (2)
- Application Insights (1)
- Smart Detector Alert Rules (1)

#### Network (1)
- Network Watcher (East US)

---

## Security Vulnerabilities & Misconfigurations

### CRITICAL Severity Issues

#### 1. Storage Account Public Network Access (CRITICAL)
**Resource:** `stouseshareddev`, `stouse2icbdev`
**Finding:** Both storage accounts allow unrestricted public network access (`publicNetworkAccess: Enabled`, `defaultAction: Allow`)

**Risk:**
- Violates SOC 2 Security & Confidentiality requirements
- Exposes sensitive data to internet-based attacks
- No network segmentation or access controls

**Remediation:**
- Disable public network access
- Implement Private Endpoints for secure connectivity
- Configure network rules with IP whitelisting or VNet integration
- Enable firewall rules with default deny

#### 2. Storage Account Blob Public Access Enabled (CRITICAL)
**Resource:** `stouse2icbdev`
**Finding:** `allowBlobPublicAccess: true` permits anonymous public access to blob containers

**Risk:**
- Data exfiltration and unauthorized access
- Violates data confidentiality requirements
- Common vector for data breaches

**Remediation:**
- Set `allowBlobPublicAccess: false`
- Use Shared Access Signatures (SAS) with time-limited tokens
- Implement Azure AD authentication

#### 3. Storage Account Missing Infrastructure Encryption (CRITICAL)
**Resource:** Both storage accounts
**Finding:** `requireInfrastructureEncryption: false/null` - missing double encryption layer

**Risk:**
- Insufficient encryption at rest
- Non-compliance with SOC 2 confidentiality controls
- Regulatory compliance violations

**Remediation:**
- Enable infrastructure encryption at storage account creation
- Use customer-managed keys (CMK) in Azure Key Vault
- Enable double encryption for sensitive workloads

#### 4. Key Vault Missing Purge Protection (CRITICAL)
**Resource:** `kv-use2-icb-dev`, `kv-use-shared-dev`
**Finding:** `enablePurgeProtection: null` - Key Vault can be permanently deleted

**Risk:**
- Permanent data loss of secrets, keys, certificates
- No recovery mechanism for accidental deletion
- Violates SOC 2 Availability requirements

**Remediation:**
- Enable purge protection on all Key Vaults
- Increase soft delete retention to 90 days minimum
- Implement RBAC controls for Key Vault deletion

#### 5. Key Vault Public Network Access (CRITICAL)
**Resource:** Both Key Vaults
**Finding:** `publicNetworkAccess: Enabled`, `networkAcls: null`

**Risk:**
- Secrets and keys accessible from internet
- No network isolation or access restrictions
- Attack surface for credential theft

**Remediation:**
- Disable public network access
- Implement Private Endpoints
- Configure network ACLs with IP whitelisting
- Use VNet integration for trusted networks

#### 6. PostgreSQL Public Network Access (CRITICAL)
**Resource:** `psqlflxsvr-use2-infracodebase-dev`
**Finding:** `publicNetworkAccess: Enabled`, no VNet integration

**Risk:**
- Database exposed to internet attacks
- SQL injection and brute force attack vectors
- Non-compliance with network isolation requirements

**Remediation:**
- Disable public network access
- Deploy into VNet with delegated subnet
- Use Private DNS zones for name resolution
- Implement Azure Private Link

#### 7. PostgreSQL Missing Azure AD Authentication (CRITICAL)
**Resource:** `psqlflxsvr-use2-infracodebase-dev`
**Finding:** `activeDirectoryAuth: Disabled`, `passwordAuth: Enabled`

**Risk:**
- Weak authentication mechanism
- No centralized identity management
- Password-based authentication vulnerabilities

**Remediation:**
- Enable Azure AD authentication
- Disable password authentication after migration
- Use managed identities for application access
- Implement multi-factor authentication

#### 8. Web App Public Network Access (CRITICAL)
**Resource:** `app-infracodebase-use2-dev`
**Finding:** `publicNetworkAccess: Enabled`, no IP restrictions

**Risk:**
- Application exposed to DDoS attacks
- No access control for management endpoints
- SCM endpoint publicly accessible

**Remediation:**
- Implement IP restrictions for management endpoints
- Use Azure Front Door with WAF
- Deploy into VNet with Private Endpoints
- Configure SCM IP restrictions

---

### HIGH Severity Issues

#### 9. Storage Account Shared Key Access Enabled (HIGH)
**Resource:** Both storage accounts
**Finding:** `allowSharedKeyAccess: true`

**Risk:**
- Weak authentication using storage account keys
- Key rotation challenges
- Non-compliance with zero-trust principles

**Remediation:**
- Disable shared key access: `allowSharedKeyAccess: false`
- Enforce Azure AD authentication only
- Use managed identities for application access

#### 10. PostgreSQL High Availability Disabled (HIGH)
**Resource:** `psqlflxsvr-use2-infracodebase-dev`
**Finding:** `highAvailability: { mode: Disabled, state: NotEnabled }`

**Risk:**
- Single point of failure
- No automatic failover capability
- Violates SOC 2 Availability requirements

**Remediation:**
- Enable Zone-Redundant High Availability
- Configure standby server in different availability zone
- Implement automated backup retention (currently 7 days)

#### 11. PostgreSQL Auto-Grow Storage Disabled (HIGH)
**Resource:** `psqlflxsvr-use2-infracodebase-dev`
**Finding:** `storage: { autoGrow: Disabled }`

**Risk:**
- Service outage when storage fills up
- Application downtime
- Data loss during write operations

**Remediation:**
- Enable auto-grow storage
- Set appropriate storage thresholds
- Implement monitoring alerts for storage capacity

#### 12. PostgreSQL Geo-Redundant Backup Disabled (HIGH)
**Resource:** `psqlflxsvr-use2-infracodebase-dev`
**Finding:** `backup: { geoRedundantBackup: Disabled }`

**Risk:**
- No disaster recovery capability
- Data loss in regional outage
- Violates business continuity requirements

**Remediation:**
- Enable geo-redundant backups
- Implement read replicas in secondary region
- Test disaster recovery procedures

#### 13. Web App TLS Configuration Missing (HIGH)
**Resource:** `app-infracodebase-use2-dev`
**Finding:** `minTlsVersion: null` in siteConfig

**Risk:**
- Vulnerable to SSL/TLS downgrade attacks
- Non-compliance with encryption standards
- Man-in-the-middle attack vector

**Remediation:**
- Set `minTlsVersion: "1.2"`
- Enforce HTTPS-only (already enabled: `httpsOnly: true`)
- Configure TLS cipher suites

#### 14. Web App Missing Managed Identity for Key Vault (HIGH)
**Resource:** `app-infracodebase-use2-dev`
**Finding:** SystemAssigned identity exists but `keyVaultReferenceIdentity: "SystemAssigned"` not properly configured for secure Key Vault access

**Risk:**
- Application may use connection strings in config
- Secrets management not centralized
- Credential exposure risk

**Remediation:**
- Configure Key Vault references using managed identity
- Store all secrets in Key Vault
- Remove connection strings from app settings

---

### MEDIUM Severity Issues

#### 15. Storage Account Soft Delete Retention Too Short (MEDIUM)
**Resource:** Storage accounts (inferred from typical defaults)
**Finding:** Default soft delete retention may be insufficient

**Risk:**
- Limited recovery window for deleted data
- Non-compliance with data retention policies

**Remediation:**
- Enable blob soft delete with 90-day retention
- Enable container soft delete
- Enable versioning for critical containers

#### 16. Key Vault Soft Delete Retention Inconsistent (MEDIUM)
**Resource:** `kv-use2-icb-dev` (7 days), `kv-use-shared-dev` (90 days)
**Finding:** Inconsistent retention policies across Key Vaults

**Risk:**
- Inconsistent recovery capabilities
- Policy compliance gaps

**Remediation:**
- Standardize soft delete retention to 90 days
- Document retention policy rationale

#### 17. Missing Resource Locks (MEDIUM)
**Resource:** All critical resources
**Finding:** No resource locks detected on storage, databases, or Key Vaults

**Risk:**
- Accidental deletion of critical infrastructure
- No protection against administrative errors

**Remediation:**
- Apply CanNotDelete locks to production resources
- Implement approval workflows for lock removal
- Document change management procedures

---

## Threat Modeling

### Attack Vectors Identified

1. **Public Internet Exposure**
   - Direct access to storage accounts, databases, Key Vaults
   - No network segmentation or zero-trust architecture
   - DDoS and brute force attack surface

2. **Weak Authentication**
   - Shared key authentication enabled
   - Password-based database access
   - No multi-factor authentication enforcement

3. **Data Exfiltration**
   - Public blob access enabled
   - No network restrictions on data services
   - Missing data loss prevention controls

4. **Insider Threats**
   - No resource locks on critical infrastructure
   - Insufficient RBAC granularity
   - Missing audit logging for sensitive operations

5. **Availability Disruption**
   - Single points of failure (no HA)
   - Storage can fill up (auto-grow disabled)
   - No cross-region redundancy

### STRIDE Analysis

- **Spoofing:** Weak authentication mechanisms (shared keys, passwords)
- **Tampering:** No resource locks, insufficient access controls
- **Repudiation:** Missing comprehensive audit logging
- **Information Disclosure:** Public network access, blob public access
- **Denial of Service:** No HA, no DDoS protection, storage limits
- **Elevation of Privilege:** Overly permissive RBAC, no least privilege

---

## Compliance Gaps

### SOC 2 Trust Services Criteria Violations

1. **Security (CC6.1):** Public network access violates logical access controls
2. **Confidentiality (CC7.2):** Missing encryption at rest (infrastructure encryption)
3. **Availability (CC9.1):** No high availability or disaster recovery
4. **Processing Integrity (CC10.2):** No data integrity verification
5. **Privacy (P4.1):** Public blob access violates data protection requirements

### Azure Well-Architected Framework Gaps

1. **Security Pillar:** Zero-trust principles not implemented
2. **Reliability Pillar:** Single points of failure, no HA
3. **Operational Excellence:** Inconsistent configurations, missing monitoring
4. **Performance Efficiency:** Basic tier usage, no scaling configured
5. **Cost Optimization:** Standard_LRS without geo-redundancy consideration

---

## Recommended Remediation Priority

### Phase 1: Immediate (Critical - 24-48 hours)
1. Disable public blob access on `stouse2icbdev`
2. Disable public network access on all Key Vaults
3. Disable public network access on PostgreSQL
4. Enable purge protection on Key Vaults
5. Configure network rules on storage accounts

### Phase 2: Short-term (High - 1-2 weeks)
1. Enable Azure AD authentication on PostgreSQL
2. Disable shared key access on storage accounts
3. Deploy Private Endpoints for all PaaS services
4. Enable high availability on PostgreSQL
5. Configure TLS 1.2 minimum on Web App
6. Enable geo-redundant backups

### Phase 3: Medium-term (Medium - 2-4 weeks)
1. Implement VNet integration architecture
2. Deploy Azure Front Door with WAF
3. Enable infrastructure encryption on new storage accounts
4. Implement resource locks
5. Standardize monitoring and alerting
6. Conduct security awareness training

---

## Next Steps

1. Review and prioritize remediation based on risk tolerance
2. Generate secure IaC (Bicep and Terraform) with security controls
3. Implement infrastructure-as-code CI/CD pipeline
4. Enable Azure Policy for continuous compliance
5. Configure Microsoft Defender for Cloud recommendations
6. Schedule regular security assessments

---

**End of Report**
