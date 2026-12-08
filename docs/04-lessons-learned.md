# Lessons Learned & Retrospective

## Cross-Account IAM & Terraform Multi-Provider Design

### What Worked Well
- Separating **Security**, **Workload**, and **Logging** accounts cleanly limits blast radius and prevents workloads from modifying or deleting their own CloudTrail audit logs.
- Enforcing both `aws:MultiFactorAuthPresent` and `sts:ExternalId` in trust policies protects against credential leakage and confused-deputy attacks.

### Challenges & Fixes
- **Per-Account Policy Scope:** IAM managed policies are account-scoped resources; instantiating the `iam-policy` module in the Security account and passing its ARN to Workload/Logging roles fails at apply time. Creating policy instances under each target provider (`aws.workload` and `aws.logging`) resolved the dependency cleanly.
- **Documentation Hygiene:** Console screenshots and documentation initially retained account IDs and personal email addresses in text/metadata. Sanitizing all repository artifacts and automating `terraform fmt`/`validate` in CI ensures the repository is safe to publish and reproduce.
