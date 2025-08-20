resource "aws_cloudwatch_event_rule" "acm_approaching_expiry" {
  name        = "capture-acm-near-expiry-events"
  description = "Capture all ACM near expiry events"

  event_pattern = jsonencode({
    source      = ["aws.acm"]
    detail-type = ["ACM Certificate Approaching Expiration"]
  })
}

resource "aws_cloudwatch_event_target" "acm_approaching_expiry" {
  rule = aws_cloudwatch_event_rule.this.name
  arn  = aws_sns_topic.acm_approaching_expiry.arn

  depends_on = [aws_sns_topic.acm_approaching_expiry]
}

resource "aws_sns_topic" "acm_approaching_expiry" {
  name              = "acm-approaching-expiry-topic"
  kms_master_key_id = var.sns_cmk_id
}

resource "aws_sns_topic_subscription" "acm_approaching_expiry" {
  topic_arn = aws_sns_topic.acm_approaching_expiry.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

resource "aws_cloudwatch_event_permission" "acm_approaching_expiry" {
  principal    = "sns.amazonaws.com"
  action       = "events:PutEvents"
  statement_id = "AllowSNSPublishToEventRule"

  condition = {
    test     = "StringEquals"
    variable = "aws:SourceArn"
    values   = [aws_sns_topic.acm_approaching_expiry.arn]
  }
}

resource "aws_sns_topic_policy" "acm_approaching_expiry" {
  arn = aws_sns_topic.acm_approaching_expiry.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "SNS:Publish"
        Resource  = aws_sns_topic.acm_approaching_expiry.arn
      }
    ]
  })
}

resource "aws_iam_role" "acm_approaching_expiry" {
  name = "acm_approaching_expiry"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "acm_approaching_expiry" {
  role       = aws_iam_role.acm_approaching_expiry.name
  policy_arn = aws_iam_policy.acm_approaching_expiry.arn
}
