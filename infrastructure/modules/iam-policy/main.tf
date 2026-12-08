# Creates a custom IAM policy with least-privilege read-only permissions.
resource "aws_iam_policy" "read_only_policy" {
  name        = var.policy_name
  description = var.description

  policy = data.aws_iam_policy_document.read_only_policy_doc.json
}

data "aws_iam_policy_document" "read_only_policy_doc" {
  statement {
    sid       = "ReadOnlyAccess"
    effect    = "Allow"
    actions   = [
      "iam:Get*",
      "iam:List*",
      "s3:Get*",
      "s3:List*",
      "ec2:Describe*",
      "rds:Describe*",
      "cloudtrail:Describe*",
      "cloudtrail:Get*",
      "cloudtrail:List*",
    ]
    resources = ["*"]
  }
}
