# Dev environment composition across Security, Workload, and Logging accounts.

# Centralized, immutable CloudTrail logging bucket in the Logging account.
module "s3_logging" {
  source    = "../../modules/s3-logging"
  providers = {
    aws = aws.logging
  }

  security_account_id = var.security_account_id
  logging_account_id  = var.logging_account_id
  workload_account_id = var.workload_account_id
}

# Least-privilege read-only policy created inside the Workload account.
module "workload_read_only_policy" {
  source    = "../../modules/iam-policy"
  providers = {
    aws = aws.workload
  }

  policy_name = "WorkloadReadOnlyAccess"
  description = "Least-privilege read-only auditing policy for the Workload account."
}

# Least-privilege read-only policy created inside the Logging account.
module "logging_read_only_policy" {
  source    = "../../modules/iam-policy"
  providers = {
    aws = aws.logging
  }

  policy_name = "LoggingReadOnlyAccess"
  description = "Least-privilege read-only auditing policy for the Logging account."
}

# Cross-account IAM role in the Workload account (MFA + External ID enforced).
module "iam_cross_account_workload" {
  source    = "../../modules/iam-cross-account"
  providers = {
    aws = aws.workload
  }

  security_account_id = var.security_account_id
  external_id         = var.external_id
  role_name           = "WorkloadReadOnlyRole"
  policy_arn          = module.workload_read_only_policy.policy_arn
}

# Cross-account IAM role in the Logging account (MFA + External ID enforced).
module "iam_cross_account_logging" {
  source    = "../../modules/iam-cross-account"
  providers = {
    aws = aws.logging
  }

  security_account_id = var.security_account_id
  external_id         = var.external_id
  role_name           = "LoggingReadOnlyRole"
  policy_arn          = module.logging_read_only_policy.policy_arn
}

# Multi-region CloudTrail trail in the Workload account delivering to Logging S3.
module "cloudtrail" {
  source    = "../../modules/cloudtrail"
  providers = {
    aws = aws.workload
  }

  s3_bucket_name = module.s3_logging.s3_bucket_name

  depends_on = [module.s3_logging]
}
