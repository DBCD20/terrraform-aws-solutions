
variable "sns_alert_email" {
  description = "The email address to receive alerts."
  type        = string
}

variable "enable_restart_cloudtrail_function" {
  description = "Whether to re-enable CloudTrail [boolean: default: false]"
  type        = bool
  default     = false
}

variable "region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-southeast-1"
}

variable "default_tags" {
  description = "Default tags to apply to all resources."
  type        = map(string)
  default     = {}
}

variable "sns_topic_name" {
  description = "The name of the SNS topic for CloudTrail alerts."
  type        = string
  default     = "alert-disabled-cloudtrail"
}

variable "lambda_function_name" {
  description = "The name of the Lambda function to re-enable CloudTrail."
  type        = string
  default     = "restart-cloudtrail"
}

variable "cloudtrail_name" {
  description = "The name of the CloudTrail to monitor."
  type        = string
  default     = "default-cloudtrail"
}