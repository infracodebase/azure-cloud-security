# Azure Infrastructure Security Assessment & Remediation

## Overview

This repository contains the results of a comprehensive security assessment of Azure subscription **development** (3a083da7-77cd-484f-b1fa-cbd058e12c42), including vulnerability analysis, threat modeling, and secure Infrastructure-as-Code (IaC) remediation code.

## Contents

### 1. Security Assessment Report

[security_assessment_report.md](./security_assessment_report.md)

Comprehensive security analysis covering:
- **15 Azure resources** scanned across 5 resource groups
- **8 CRITICAL** and **6 HIGH** severity vulnerabilities identified
- SOC 2 compliance gaps
- Azure Well-Architected Framework violations
- Prioritized remediation roadmap

### 2. Threat Modeling Diagram

[Azure Threat Model Diagram](./azure_threat_model.json)

Visual representation of the current architecture showing:
- Attack vectors from threat actors
- Public exposure paths
- Vulnerable resources
- Trust boundaries
- Data flow paths

View the diagram in the Canvas tab or using the diagram tools.

### 3. Remediation Code

#### Bicep (Azure-Native)

Located in `./bicep/`:
- Modular architecture with separate modules for each service
- All security fixes implemented
- Validated with `az bicep build`
- Ready for deployment

Key security improvements:
- Public network access disabled on all PaaS services
- Private endpoints for secure connectivity
- Infrastructure encryption enabled
- Purge protection on Key Vault
- Azure AD authentication for PostgreSQL
- High availability and geo-redundant backups
- Resource locks to prevent accidental deletion

#### Terraform (Multi-Cloud)

Located in `./terraform/`:
- Provider: hashicorp/azurerm ~> 4.58
- Validated with `terraform validate`
- Formatted with `terraform fmt`
- Modular structure

Same security improvements as Bicep implementation.

## Key Security Fixes

### CRITICAL Issues Remediated

1. **Storage Account Security**
   - Public network access disabled
   - Blob public access disabled
   - Infrastructure encryption enabled
   - Shared key access disabled
   - Private endpoints configured

2. **Key Vault Security**
   - Purge protection enabled
   - Public network access disabled
   - Network ACLs with deny-by-default
   - RBAC authorization enforced
   - 90-day soft delete retention

3. **PostgreSQL Security**
   - Public network access disabled via VNet integration
   - Azure AD authentication enabled
   - Zone-redundant high availability
   - Geo-redundant backups enabled
   - Auto-grow storage enabled

4. **App Service Security**
   - TLS 1.2 minimum enforced
   - VNet integration configured
   - Managed identity enabled
   - IP restrictions for management endpoints
   - HTTPS-only enforced

## Deployment Instructions

### Prerequisites

- Azure CLI authenticated
- Appropriate Azure permissions (Contributor or Owner)
- Terraform 1.5+ or Bicep (latest)

### Option 1: Bicep Deployment

```bash
cd bicep

# Login to Azure
az login

# Set subscription
az account set --subscription "3a083da7-77cd-484f-b1fa-cbd058e12c42"

# Create resource group
az group create --name rg-infracodebase-dev --location eastus2

# Deploy
az deployment group create \
  --resource-group rg-infracodebase-dev \
  --template-file main.bicep \
  --parameters main.parameters.json
```

### Option 2: Terraform Deployment

```bash
cd terraform

# Copy and configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# Initialize
terraform init

# Plan
terraform plan -out=tfplan

# Apply
terraform apply tfplan
```

## Compliance & Security Standards

This infrastructure meets the following compliance requirements:

- **SOC 2 Trust Services Criteria**
  - Security (CC6.1)
  - Confidentiality (CC7.2)
  - Availability (CC9.1)

- **Azure Well-Architected Framework**
  - Security Pillar: Zero-trust architecture, encryption, private networking
  - Reliability Pillar: High availability, geo-redundancy, backup/recovery
  - Operational Excellence: Monitoring, logging, resource locks

## Asset Inventory

| Resource Type | Count | Location |
|--------------|-------|----------|
| Storage Accounts | 2 | eastus, eastus2 |
| Key Vaults | 2 | eastus, eastus2 |
| PostgreSQL Flexible Servers | 1 | eastus2 |
| App Services | 1 | eastus2 |
| Virtual Networks | 1 (new) | eastus2 |
| Log Analytics Workspaces | 2 | eastus, eastus2 |
| Application Insights | 1 | eastus2 |

## Next Steps

1. Review security assessment report
2. Prioritize remediation based on risk tolerance
3. Test deployment in non-production environment
4. Update DNS and application configurations for private endpoints
5. Configure RBAC permissions for Key Vault and Storage
6. Enable Microsoft Defender for Cloud recommendations
7. Schedule regular security assessments

## Documentation

- [Security Assessment Report](./security_assessment_report.md)
- [Bicep Modules Documentation](./bicep/)
- [Terraform Modules Documentation](./terraform/)
- [Threat Model Diagram](./azure_threat_model.json)

## Support

For questions or issues, consult the Azure Well-Architected Framework documentation and SOC 2 compliance guidelines.
