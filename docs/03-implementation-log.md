# Implementation Log

## Milestone 1: Architecture & Project Setup (Feb 2026)

### Completed
- Created multi-account design spanning Security, Workload, and Logging accounts.
- Drafted `README.md`, `ARCHITECTURE.md`, Project Charter, Risk Register, and Setup Guide.
- Structured reusable Terraform modules under `infrastructure/modules/`.

## Milestone 2: Multi-Account Deployment & Verification (Feb 23, 2026)

### Completed
- Provisioned AWS Organizations 3-account isolation (`Security`, `cs-workload`, `cs-logging`).
- Configured `WorkloadReadOnlyRole` and `LoggingReadOnlyRole` with MFA + External ID trust conditions.
- Configured multi-region CloudTrail (`management-trail`) with log file validation delivering to the centralized S3 bucket in `ap-south-1`.
- Verified cross-account STS role assumption and S3 `AWSLogs/` delivery (see `PROOF.md`).

## Milestone 3: IaC Hardening & Sanitization

### Completed
- Scoped `iam-policy` module instantiation per target account (`aws.workload` and `aws.logging`) so Terraform creates and attaches policies within the same account as each role.
- Added `AllowListBucket` and `AllowSecurityAccountRead` statements to `modules/s3-logging` and enabled `enable_log_file_validation = true` in `modules/cloudtrail`.
- Fixed CI workflow `TF_VAR_*` variable names and added 12-digit account ID validation rules.
- Sanitized all documentation, JSON policy examples, and screenshots to remove account IDs and personal emails.
