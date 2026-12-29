variable "region" { type = string }
variable "localstack_enabled" {
  type    = bool
  default = true
}
variable "localstack_endpoint" {
  type    = string
  default = "http://localhost:4566"
}
provider "aws" {
  region                      = var.region
  access_key                  = var.localstack_enabled ? "test" : null
  secret_key                  = var.localstack_enabled ? "test" : null
  skip_credentials_validation = var.localstack_enabled
  skip_metadata_api_check     = var.localstack_enabled
  skip_requesting_account_id  = var.localstack_enabled
  s3_use_path_style           = var.localstack_enabled
  dynamic "endpoints" {
    for_each = var.localstack_enabled ? [1] : []
    content {
      apigateway     = var.localstack_endpoint
      cloudformation = var.localstack_endpoint
      ec2            = var.localstack_endpoint
      ecr            = var.localstack_endpoint
      eks            = var.localstack_endpoint
      iam            = var.localstack_endpoint
      rds            = var.localstack_endpoint
      route53        = var.localstack_endpoint
      s3             = var.localstack_endpoint
      secretsmanager = var.localstack_endpoint
      sts            = var.localstack_endpoint
    }
  }
}
