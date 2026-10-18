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

resource "aws_s3_bucket" "study" {
  bucket_prefix = "3dgs-k8s-study-"
  force_destroy = true

  tags = {
    Project     = "3dgs-k8s-study"
    Environment = "learning"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "study" {
  bucket = aws_s3_bucket.study.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket_name" {
  description = "Terraformが作成したS3バケット名"
  value       = aws_s3_bucket.study.bucket
}