
## 1.  Create an SNS Topic
# SNS Topic for alerts
resource "aws_sns_topic" "alert_disabled_cloudtrail" {
  name = var.sns_topic_name
}

## 2. Add an SNS Subscription
# SNS Subscription to send alerts to an email address
resource "aws_sns_topic_subscription" "alert_disabled_cloudtrail" {
  topic_arn = aws_sns_topic.alert_disabled_cloudtrail.arn
  protocol  = "email"
  endpoint  = var.sns_alert_email
}

## 3. Create a CloudWatch Event Rule
# This rule triggers when CloudTrail is disabled
resource "aws_cloudwatch_event_rule" "alert_disabled_cloudtrail" {
  name        = "${var.lambda_function_name}-rule"
  description = "Trigger when CloudTrail is disabled"
  event_pattern = jsonencode({
    "source" : ["aws.cloudtrail"],
    "detail-type" : ["AWS API Call via CloudTrail"],
    "detail" : {
      "eventName" : ["StopLogging", "DeleteTrail"],
      "eventSource" : ["cloudtrail.amazonaws.com"]
    }
  })
}

## 4. Create a CloudWatch Event Target
# This target sends the event to the SNS topic
resource "aws_cloudwatch_event_target" "alert_disabled_cloudtrail" {
  rule = aws_cloudwatch_event_rule.alert_disabled_cloudtrail.name
  arn  = aws_sns_topic.alert_disabled_cloudtrail.arn
}
# Allow CloudWatch Events to publish to the SNS topic
resource "aws_sns_topic_policy" "alert_disabled_cloudtrail" {
  arn    = aws_sns_topic.alert_disabled_cloudtrail.arn
  policy = data.aws_iam_policy_document.alert_disabled_cloudtrail.json
}

data "aws_iam_policy_document" "alert_disabled_cloudtrail" {
  statement {
    actions = ["SNS:Publish"]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
    resources = [aws_sns_topic.alert_disabled_cloudtrail.arn]
  }
}

# IAM Role for Lambda
resource "aws_iam_role" "restart_cloudtrail" {
  name               = "enable-cloudtrail-role"
  assume_role_policy = data.aws_iam_policy_document.restart_cloudtrail_assume.json
}

# IAM: Trust relationship policy
data "aws_iam_policy_document" "restart_cloudtrail_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# EventBridge Target
resource "aws_cloudwatch_event_target" "restart_cloudtrail" {
  count = var.enable_restart_cloudtrail_function ? 1 : 0

  rule      = aws_cloudwatch_event_rule.alert_disabled_cloudtrail.name
  target_id = "invoke_lambda"
  arn       = aws_lambda_function.restart_cloudtrail[0].arn
}

# Allow EventBridge to invoke Lambda
resource "aws_lambda_permission" "restart_cloudtrail" {
  count = var.enable_restart_cloudtrail_function ? 1 : 0

  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.restart_cloudtrail[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.alert_disabled_cloudtrail.arn
}

# IAM Policy granting necessary permissions
data "aws_iam_policy_document" "restart_cloudtrail" {
  count = var.enable_restart_cloudtrail_function ? 1 : 0

  statement {
    sid       = "AllowLogs"
    actions   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["arn:aws:logs:*:*:*"]
  }

  statement {
    sid       = "AllowCloudTrail"
    actions   = ["cloudtrail:StartLogging"]
    resources = ["arn:aws:cloudtrail:*:*:trail/${var.cloudtrail_name}"]
  }
}

resource "aws_iam_role_policy" "restart_cloudtrail" {
  count  = var.enable_restart_cloudtrail_function ? 1 : 0
  role   = aws_iam_role.restart_cloudtrail.id
  policy = data.aws_iam_policy_document.restart_cloudtrail[0].json
}

# Lambda Function
resource "aws_lambda_function" "restart_cloudtrail" {
  count = var.enable_restart_cloudtrail_function ? 1 : 0

  function_name    = var.lambda_function_name
  filename         = data.archive_file.restart_cloudtrail[0].output_path
  source_code_hash = data.archive_file.restart_cloudtrail[0].output_base64sha256
  handler          = "restart-cloudtrail.lambda_handler"

  environment {
    variables = {
      SNS_TOPIC_ARN   = aws_sns_topic.alert_disabled_cloudtrail.arn
      CLOUDTRAIL_NAME = var.cloudtrail_name
    }
  }

  role = aws_iam_role.restart_cloudtrail.arn

  depends_on = [
    data.aws_iam_policy_document.restart_cloudtrail
  ]
}

data "archive_file" "restart_cloudtrail" {
  count       = var.enable_restart_cloudtrail_function ? 1 : 0
  type        = "zip"
  source_dir  = "${path.module}/lambda/restart-cloudtrail.py"
  output_path = "${path.module}/lambda.zip"
}