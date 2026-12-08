variable "policy_name" {
  description = "Name of the IAM read-only policy."
  type        = string
  default     = "ReadOnlyAccess"
}

variable "description" {
  description = "Description of the IAM policy."
  type        = string
  default     = "Provides least-privilege read-only access to AWS audit resources."
}
