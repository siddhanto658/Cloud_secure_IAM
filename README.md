# Cloud Secure IAM

A multi-account AWS IAM and centralized audit-logging architecture implementing AWS Well-Architected Framework security controls (MFA enforcement, External ID confused-deputy protection, least-privilege IAM, and immutable CloudTrail delivery).

![AWS](https://img.shields.io/badge/AWS-3_Accounts-orange) ![Terraform](https://img.shields.io/badge/Terraform-Modular_IaC-blue) ![Security](https://img.shields.io/badge/Zero_Trust-MFA_+_ExternalID-green)

> **Security Note:** All AWS account IDs, bucket suffixes, and External ID values shown in this repository are **sanitized example placeholders** (e.g., `111122223333`, `<SECURITY_ACCOUNT_ID>`). Replace them in your local `terraform.tfvars` (gitignored) before deploying.

---

## Project Overview

Single-account AWS setups concentrate blast radius and let workloads tamper with their own audit logs. This repository isolates duties across three AWS Organizations accounts:

| Account | Role | Purpose |
|---|---|---|
| **Security Account** | Identity & Audit Hub | Houses human IAM users with hardware/virtual MFA; assumes cross-account read-only roles |
| **Workload Account** | Application Environment | Runs workloads; ships multi-region CloudTrail events with log-file validation |
| **Logging Account** | Immutable Log Vault | Owns the centralized S3 audit bucket with public-access block and explicit `Deny` on log deletion |

---

## Architecture

```text
+-----------------------------------------------------------------------------+
|                        AWS MULTI-ACCOUNT ARCHITECTURE                        |
+-----------------------------------------------------------------------------+
|                                                                             |
|  +-----------------------+    STS     +-----------------------+             |
|  |   SECURITY ACCOUNT    |----------->|   WORKLOAD ACCOUNT    |             |
|  | <SECURITY_ACCOUNT_ID> | MFA +      | <WORKLOAD_ACCOUNT_ID> |             |
|  |                       | ExternalId |                       |             |
|  |  IAM User (MFA)       |            |  WorkloadReadOnlyRole |             |
|  +-----------+-----------+            |  CloudTrail           |             |
|              |                        +-----------+-----------+             |
|              | STS (MFA + ExternalId)             |                         |
|              v                                    | Management Events       |
|  +-----------------------+                        | (Multi-Region +         |
|  |   LOGGING ACCOUNT     |<-----------------------+  Log Validation)        |
|  |  <LOGGING_ACCOUNT_ID> |                                                  |
|  |                       |                                                  |
|  |  LoggingReadOnlyRole  |                                                  |
|  |  S3 Bucket:           |                                                  |
|  |  cloud-secure-iam-    |  SSE-S3 (AES256) + Versioning                    |
|  |  logging-bucket-      |  Public Access Blocked + Deny s3:DeleteObject    |
|  |  <LOGGING_ACCOUNT_ID> |                                                  |
|  +-----------------------+                                                  |
|                                                                             |
+-----------------------------------------------------------------------------+
```

---

## Repository Structure

```text
Cloud_secure_IAM/
├── .github/workflows/
│   └── terraform-ci.yml                 # Automated fmt + init + validate (+ plan when creds exist)
├── docs/                                # Architecture charter, risk register, setup & design docs
├── infrastructure/
│   ├── environments/dev/
│   │   ├── main.tf                      # Composes S3 logging, per-account IAM policies, roles, CloudTrail
│   │   ├── providers.tf                 # Multi-account providers (default, aws.workload, aws.logging)
│   │   ├── variables.tf                 # 12-digit AWS account ID validation & sensitive external_id
│   │   ├── outputs.tf                   # Role ARNs, bucket name, trail ARN, redacted CLI helper
│   │   └── terraform.tfvars.example     # Sanitized template (copy to gitignored terraform.tfvars)
│   └── modules/
│       ├── cloudtrail/                  # Multi-region CloudTrail with log file validation
│       ├── iam-cross-account/           # STS AssumeRole trust policy (MFA + External ID)
│       ├── iam-policy/                  # Least-privilege read-only IAM policy
│       └── s3-logging/                  # Encrypted, versioned, deletion-protected S3 log vault
├── ss/                                  # Redacted AWS Console verification screenshots
├── ARCHITECTURE.md                      # Detailed system design
├── PROOF.md                             # Console verification screenshots & role permissions summary
├── s3-bucket-policy.json                # Reference S3 bucket policy (parameterized placeholders)
└── README.md
```

---

## Quick Start (Terraform)

### Prerequisites

- 3 AWS Accounts (Security, Workload, Logging) under AWS Organizations
- Bootstrap `cs-admin` role in Workload and Logging accounts trusting `<SECURITY_ACCOUNT_ID>`
- Terraform `>= 1.6.0` and AWS CLI v2 configured for the Security account
- MFA enabled on your Security account IAM user

### 1. Configure Variables Locally

```bash
git clone https://github.com/siddhanto658/Cloud_secure_IAM.git
cd Cloud_secure_IAM/infrastructure/environments/dev

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your actual 12-digit AWS account IDs and a unique External ID
```

Example `terraform.tfvars` (using sanitized placeholder values):

```hcl
security_account_id = "111122223333" # Example placeholder
workload_account_id = "444455556666" # Example placeholder
logging_account_id  = "777788889999" # Example placeholder

region      = "ap-south-1"
external_id = "replace-with-random-secret-external-id"
```

### 2. Validate and Deploy

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

---

## Verification & Testing

Assume the cross-account roles from the Security account using temporary STS credentials (replace all placeholders with your own values):

```bash
# Assume WorkloadReadOnlyRole
aws sts assume-role \
  --role-arn "arn:aws:iam::<WORKLOAD_ACCOUNT_ID>:role/WorkloadReadOnlyRole" \
  --role-session-name "WorkloadAuditSession" \
  --external-id "<YOUR_EXTERNAL_ID>" \
  --serial-number "arn:aws:iam::<SECURITY_ACCOUNT_ID>:mfa/<YOUR_IAM_USERNAME>" \
  --token-code "<6_DIGIT_MFA_CODE>"

# Assume LoggingReadOnlyRole
aws sts assume-role \
  --role-arn "arn:aws:iam::<LOGGING_ACCOUNT_ID>:role/LoggingReadOnlyRole" \
  --role-session-name "LoggingAuditSession" \
  --external-id "<YOUR_EXTERNAL_ID>" \
  --serial-number "arn:aws:iam::<SECURITY_ACCOUNT_ID>:mfa/<YOUR_IAM_USERNAME>" \
  --token-code "<6_DIGIT_MFA_CODE>"
```

| Control | Expected Behavior | Status |
|---|---|---|
| Cross-account `sts:AssumeRole` with MFA + External ID | Returns temporary STS credentials | Verified ([PROOF.md](PROOF.md)) |
| Assumption without MFA or wrong `ExternalId` | Explicit AccessDenied | Enforced by trust policy |
| Multi-region CloudTrail delivery | Management logs written to `AWSLogs/<WORKLOAD_ACCOUNT_ID>/CloudTrail/` | Verified ([PROOF.md](PROOF.md)) |
| Log deletion (`s3:DeleteObject`) | Denied for all principals | Enforced by bucket policy |

---

## Documentation

- [PROOF.md](PROOF.md) — Redacted AWS Console verification evidence
- [ARCHITECTURE.md](ARCHITECTURE.md) — Component breakdown and security model
- [docs/05-setup-guide.md](docs/05-setup-guide.md) — Multi-account bootstrap guide
- [docs/01-project-charter.md](docs/01-project-charter.md) — Project scope and success criteria

---

## Author

**Siddhanto Goswami** — [github.com/siddhanto658](https://github.com/siddhanto658)
