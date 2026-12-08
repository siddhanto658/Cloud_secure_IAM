# Creates a multi-region CloudTrail trail in the Workload account with log file validation.
resource "aws_cloudtrail" "main" {
  name                          = "management-trail"
  s3_bucket_name                = var.s3_bucket_name
  is_multi_region_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true
}
