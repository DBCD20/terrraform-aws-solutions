locals {
  default_tags = merge({
    Project   = "terraform-aws-detect-disabled-cloudtrail"
    Terraform = "true"
  }, var.default_tags)
}