# Cloud Secure IAM — Verification Proof

This document records the live multi-account AWS verification of the Cloud Secure IAM architecture. All sensitive identifiers (AWS account IDs, Organization ID, personal email addresses, and bucket suffixes) have been redacted in both text and screenshots.

## Verified Architecture

```text
+-----------------------+    STS     +-----------------------+
|   Security Account    |----------->|   Workload Account    |
| <SECURITY_ACCOUNT_ID> | MFA +      | <WORKLOAD_ACCOUNT_ID> |
| IAM User (MFA)        | ExternalId | WorkloadReadOnlyRole  |
+-----------+-----------+            | CloudTrail            |
            |                        +-----------+-----------+
            | STS (MFA + ExternalId)             |
            v                                    | Management Events
+-----------------------+                        | (ap-south-1 + Global)
|   Logging Account     |<-----------------------+
|  <LOGGING_ACCOUNT_ID> |
|  LoggingReadOnlyRole  |
|  Immutable S3 Vault   |
+-----------------------+
```

---

## 1. AWS Organizations (3-Account Isolation)

![AWS Organizations](ss/Screenshot%202026-02-23%20130943.png)

- **Management / Security Account:** Identity hub (`<SECURITY_ACCOUNT_ID>`)
- **Workload Account:** `cs-workload` (`<WORKLOAD_ACCOUNT_ID>`)
- **Logging Account:** `cs-logging` (`<LOGGING_ACCOUNT_ID>`)

---

## 2. Cross-Account Role — Permissions Policy

![WorkloadReadOnlyRole Permissions](ss/Screenshot%202026-02-23%20131833.png)

- **Role:** `WorkloadReadOnlyRole` in `cs-workload`
- **Least-Privilege Policies Attached:** `AmazonS3ReadOnlyAccess`, `IAMReadOnlyAccess`, `ReadOnlyAccess1`

---

## 3. Cross-Account Role — Trust Policy

![WorkloadReadOnlyRole Trust Policy](ss/Screenshot%202026-02-23%20131750.png)

- **Trusted Principal:** `arn:aws:iam::<SECURITY_ACCOUNT_ID>:root`
- **Condition:** `aws:MultiFactorAuthPresent = "true"` (and `sts:ExternalId = "<YOUR_EXTERNAL_ID>"` in the Terraform trust policy module)

---

## 4. Multi-Region CloudTrail Configuration

![CloudTrail management-trail](ss/Screenshot%202026-02-23%20142240.png)

- **Trail Name:** `management-trail`
- **Multi-region Trail:** Yes (ap-south-1 primary + global service events)
- **Log File Validation:** Enabled (verified digest delivery)
- **Target Bucket:** `cloud-secure-iam-logging-bucket-<LOGGING_ACCOUNT_ID>`

---

## 5. Centralized S3 Log Delivery

![S3 AWSLogs Delivery](ss/Screenshot%202026-02-23%20142428.png)

- **Bucket:** `cloud-secure-iam-logging-bucket-<LOGGING_ACCOUNT_ID>` (AES-256 encryption, versioning enabled, explicit `Deny` on `s3:DeleteObject`)
- **Verified Delivery Prefix:** `AWSLogs/<WORKLOAD_ACCOUNT_ID>/CloudTrail/`

---

## Verification Summary

| Control | Verification | Status |
|---|---|---|
| 3 AWS Accounts via Organizations | Separated Security, Workload, and Logging accounts | Verified |
| `WorkloadReadOnlyRole` & `LoggingReadOnlyRole` | Assumed via STS with MFA from Security account | Verified |
| Multi-region CloudTrail + Log File Validation | Active trail delivering digests and event logs | Verified |
| Centralized S3 Logging Bucket | Logs written under `AWSLogs/`; deletion denied by policy | Verified |

**Region:** `ap-south-1` (Mumbai) | **Verified:** February 23, 2026
