# Project Charter

## 1. Project Title
Cloud_secure_IAM

## 2. Project Owner
Siddhanto Goswami

## 3. Project Goal
Establish a secure, auditable, and reproducible multi-account AWS IAM and centralized CloudTrail logging architecture enforcing least privilege, MFA, and External ID trust controls.

## 4. Objectives
- Implement cross-account IAM roles requiring both MFA and an External ID.
- Enforce least-privilege read-only permissions inside each target account.
- Centralize multi-region CloudTrail logs into an immutable S3 bucket in a dedicated Logging account.
- Define all resources modularly using Terraform and validate changes via GitHub Actions.

## 5. Scope
### In-Scope
- Modular Terraform configuration for IAM policies, cross-account roles, centralized S3 logging, and CloudTrail.
- Cross-account `sts:AssumeRole` access from Security Account to Workload and Logging Accounts.
- Architecture, setup, risk, and verification documentation.

### Out-of-Scope
- AI/ML anomaly detection.
- External SIEM ingestion (Splunk, ELK).
- Automated billing alerts beyond AWS Free Tier guardrails.

## 6. Success Criteria
- A principal in the Security Account assumes `WorkloadReadOnlyRole` and `LoggingReadOnlyRole` only with valid MFA and External ID.
- Cross-account assumption without MFA or with an invalid External ID is denied.
- CloudTrail delivers multi-region management events with log file validation enabled into the Logging S3 bucket.
- `s3:DeleteObject` is explicitly denied by bucket policy.
- `terraform fmt -check -recursive` and `terraform validate` pass in CI.

## 7. Budget & Timeline
- **Budget:** $0.00 (AWS Free Tier)
- **Timeline:** 2 weeks (February 2026)
