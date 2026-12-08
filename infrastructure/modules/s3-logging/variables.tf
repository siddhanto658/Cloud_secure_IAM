variable "security_account_id" {
  description = "The AWS Account ID of the Security account granted read-only log access."
  type        = string
}

variable "logging_account_id" {
  description = "The AWS Account ID of the Logging account where the S3 bucket lives."
  type        = string
}

variable "workload_account_id" {
  description = "The AWS Account ID of the Workload account writing CloudTrail logs."
  type        = string
}
