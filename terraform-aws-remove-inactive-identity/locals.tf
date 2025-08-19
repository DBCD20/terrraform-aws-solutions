locals {
  default_tags = merge({
    Terraform = true
  }, var.default_tags)
}