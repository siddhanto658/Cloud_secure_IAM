terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# IMPORTANT: Before running Terraform, create the bootstrap role "cs-admin" in
# the Workload and Logging accounts trusting your Security account:
#
#   {
#     "Version": "2012-10-17",
#     "Statement": [{
#       "Effect": "Allow",
#       "Principal": { "AWS": "arn:aws:iam::<SECURITY_ACCOUNT_ID>:root" },
#       "Action": "sts:AssumeRole"
#     }]
#   }
#
# Attach AdministratorAccess to "cs-admin" for initial provisioning.

# Default provider: Security Account (administrative hub)
provider "aws" {
  region = var.region
}

# Provider alias: Workload Account
provider "aws" {
  alias  = "workload"
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.workload_account_id}:role/cs-admin"
    session_name = "TerraformWorkload"
  }
}

# Provider alias: Logging Account
provider "aws" {
  alias  = "logging"
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.logging_account_id}:role/cs-admin"
    session_name = "TerraformLogging"
  }
}
