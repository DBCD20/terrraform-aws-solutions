data "aws_iam_policy_document" "remove_inactive_identity" {
  statement {
    actions = [
      "cloudtrail:LookupEvents",
      "organizations:ListAccounts",
      "sso:ListAccountAssignments",
      "sso:ListPermissionSets",
      "sso:ListInstances",
      "sso:DeleteAccountAssignment",
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "identitystore:ListUsers",
      "identitystore:DeleteUser"
    ]
    resources = ["*"]
    effect    = "Allow"
  }
}

resource "aws_iam_role_policy" "remove_inactive_identity" {
  name   = "remove-inactive-identity-policy"
  role   = aws_iam_role.remove_inactive_identity.id
  policy = data.aws_iam_policy_document.remove_inactive_identity.json
}

resource "aws_iam_role" "remove_inactive_identity" {
  name               = "remove-inactive-identity-lambda-exec-role"
  assume_role_policy = data.aws_iam_policy_document.remove_inactive_identity.json
}

resource "aws_lambda_function" "remove_inactive_identity" {
  function_name    = "remove_inactive_identity"
  role             = aws_iam_role.remove_inactive_identity.arn
  handler          = "index.handler"
  runtime          = "python3.9"
  source_code_hash = data.archive_file.remove_inactive_identity.output_base64sha256
  filename         = data.archive_file.remove_inactive_identity.output_path

  environment {
    variables = {
      AWS_REGION = var.aws_region
    }
  }

  depends_on = [
    aws_iam_role_policy.remove_inactive_identity,
    aws_iam_role.remove_inactive_identity,
    data.archive_file.remove_inactive_identity
  ]
}

data "archive_file" "remove_inactive_identity" {
  type             = "zip"
  source_file      = "${path.module}/lambda_function.py"
  output_file_mode = "0755"
  output_path      = "${path.module}/remove_inactive_identity.zip"
}