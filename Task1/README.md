# Azure Infrastructure Automation - Task 1

## Overview

This Terraform configuration provisions the following Azure resources:

| Resource | Name | Configuration |
|----------|------|---------------|
| **Resource Group** | `sre-challenge-flaschenpost` | Location: West Europe, Tag: department=SRE |
| **Storage Account** | `srechallengeforflaschenpost` | SKU: Standard_LRS, Tier: Hot, Tag: department=SRE |
| **Blob Container** | `sre` | Access: Private |

### Key Features

- ✅ Automated infrastructure provisioning
- ✅ Secure by default (HTTPS, TLS 1.2)
- ✅ Comprehensive tagging for cost tracking
- ✅ Input validation for all variables
- ✅ Sensitive outputs properly marked
- ✅ Optional features

## 📦 Prerequisites

### Required Tools

| Tool | Version | Purpose |
|------|---------|---------|
| **Terraform** | = 1.53.0 | Infrastructure as Code |
| **Azure CLI** | >= 2.0 | Azure authentication |

```bash
# Login to Azure
az login

# Initialize Terraform (downloads providers)
terraform init


# Check for syntax errors
terraform validate

# Generate and review execution plan
terraform plan

# Save plan to file
terraform plan -out=plan.out

### Step 7: Save Plan Output (Task Requirement)

# Save plan in human-readable format
terraform show plan.out > terraform-plan.txt

# Save plan in JSON format
terraform show -json plan.out | jq > terraform-plan.json