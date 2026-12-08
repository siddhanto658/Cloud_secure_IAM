# Setup Guide: Multi-Account AWS Environment

This guide summarizes the multi-account AWS setup used for `Cloud_secure_IAM` while keeping within AWS Free Tier limits.

## 1. Account Structure (AWS Organizations)
Create three accounts under AWS Organizations:
- **Security Account:** Management / identity hub where IAM users with MFA live.
- **Workload Account:** Target environment for application resources and CloudTrail emission.
- **Logging Account:** Isolated audit vault owning the centralized S3 bucket.

## 2. Security Guardrails
- Enable MFA on root users across all accounts and on the administrative IAM user in the Security account.
- Create the bootstrap `cs-admin` role in the Workload and Logging accounts trusting `<SECURITY_ACCOUNT_ID>` for Terraform execution.
- Configure an AWS Zero-Spend Budget alert in Billing to flag unexpected charges.

## 3. Local Terraform Configuration
1. Copy the sanitized variable template:
   ```bash
   cd infrastructure/environments/dev
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Populate `terraform.tfvars` (gitignored) with your three 12-digit AWS Account IDs and a unique `external_id`.
3. Run `terraform init && terraform validate && terraform plan`.
