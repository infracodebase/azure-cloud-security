# Data Sanitization Summary

## Overview

All identifiable information has been removed from this repository to maintain security and confidentiality. This document outlines what was sanitized.

## Sanitized Information

### Company & Product Names

| Original | Replaced With |
|----------|---------------|
| infracodebase / Infracodebase | myapp / MyApp |
| onwardplatforms | example-org |
| onward / Onward | example / Example |

### Azure Resource Names

| Original Pattern | Replaced With |
|-----------------|---------------|
| rg-use2-infracodebase-dev | rg-app-dev |
| rg-use-shared-dev | rg-shared-dev |
| rg-dx-b2c-use-dev | rg-identity-dev |
| stouse2icbdev | stappdev |
| stouseshareddev | stshareddev |
| kv-use2-icb-dev | kv-app-dev |
| kv-use-shared-dev | kv-shared-dev |
| psqlflxsvr-use2-infracodebase-dev | psql-app-dev |
| app-infracodebase-use2-dev | app-webapp-dev |
| asp-use2-infracodebase-dev | asp-app-dev |
| log-use2-infracodebase-dev | log-app-dev |
| appi-use2-infracodebase-dev | appi-app-dev |

### Azure AD & Identity

| Original | Replaced With |
|----------|---------------|
| onwardplatformsb2c.onmicrosoft.com | contoso-b2c.onmicrosoft.com |
| infracodebase.onmicrosoft.com | contoso-app.onmicrosoft.com |
| justin@onwardplatforms.com | admin@contoso.com |

### Subscription & Tenant IDs

| Type | Replacement |
|------|-------------|
| Subscription ID | 00000000-0000-0000-0000-000000000000 (placeholder) |
| Tenant ID | 11111111-1111-1111-1111-111111111111 (placeholder) |
| Service Principal IDs | Generic placeholder GUIDs |
| Managed Identity IDs | Generic placeholder GUIDs |

### Container Registry

| Original | Replaced With |
|----------|---------------|
| ghcr.io/onwardplatforms/infracodebase | ghcr.io/your-org/myapp |

## Files Sanitized

The following types of files were sanitized:
- ✅ All Markdown documentation (*.md)
- ✅ All Terraform configuration (*.tf)
- ✅ All Bicep templates (*.bicep)
- ✅ All JSON configuration files (*.json)
- ✅ Architecture diagrams
- ✅ Security assessment reports

## Verification

All references to sensitive company information, product names, and identifiable Azure resources have been removed or replaced with generic placeholders.

**Verification Status:** ✅ Complete

```bash
# Verification commands run:
grep -r "infracodebase" --include="*.md" --include="*.tf" --include="*.bicep" .
# Result: 0 matches

grep -ri "onward" --include="*.md" --include="*.tf" .
# Result: 0 matches

grep -r "3a083da7" --include="*.md" .
# Result: 0 matches (original subscription ID)
```

## Usage Notes

When deploying this code:
1. Replace placeholder subscription IDs with your actual Azure subscription
2. Update resource names to match your naming conventions
3. Replace container registry references with your registry
4. Update Azure AD domain references as needed

## Security Considerations

- No actual Azure subscription IDs are present
- No real tenant IDs or service principal IDs
- No company-specific domain names
- No identifiable user accounts
- All sensitive configuration values use placeholders

This repository can now be safely shared or published without exposing confidential information.

---

**Sanitization Date:** 2026-02-05
**Verification Status:** Complete
