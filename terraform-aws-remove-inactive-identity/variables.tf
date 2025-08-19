variable "default_tags" {
  type        = map(string)
  description = "Default tags to be applied to all resources created by this module."
  default     = {}
}

variable "aws_region" {
  type        = string
  description = "AWS region where resources will be created."
  default     = "us-east-1"
}