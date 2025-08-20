provider "aws" {
  region = var.region
  default_tags {
    tags = merge({
      Project   = "Detect Disabled Cloudtrail"
      Terraform = "true"
    }, var.default_tags)
  }
}
