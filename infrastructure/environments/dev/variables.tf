variable "region" {
  description = "The AWS region to deploy resources to."
  type        = string
  default     = "ap-south-1"
}

variable "security_account_id" {
  description = "The 12-digit AWS Account ID of the Security account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.security_account_id))
    error_message = "security_account_id must be a 12-digit AWS account ID."
  }
}

variable "workload_account_id" {
  description = "The 12-digit AWS Account ID of the Workload account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.workload_account_id))
    error_message = "workload_account_id must be a 12-digit AWS account ID."
  }
}

variable "logging_account_id" {
  description = "The 12-digit AWS Account ID of the Logging account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.logging_account_id))
    error_message = "logging_account_id must be a 12-digit AWS account ID."
  }
}

variable "external_id" {
  description = "Secret external ID required for cross-account role assumption."
  type        = string
  sensitive   = true

  validation {
    condition     = length(trimspace(var.external_id)) >= 8
    error_message = "external_id must be at least 8 non-whitespace characters."
  }
}
