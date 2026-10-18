terraform {
  required_version = "~> 1.16.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-1"
}

data "aws_caller_identity" "current" {}

output "connected_as_terraform_learner" {
  description = "正しいIAMユーザーとして接続できているか"
  value = endswith(
    data.aws_caller_identity.current.arn,
    ":user/terraform-learner"
  )
}