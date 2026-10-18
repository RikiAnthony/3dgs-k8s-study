terraform {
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

resource "aws_ecr_repository" "api" {
  name                 = "3dgs-api"
  image_tag_mutability = "MUTABLE"

  # 学習終了時、イメージが入っていてもdestroyできるようにする
  force_delete = true

  # pushしたDockerイメージを基本スキャンする
  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Project   = "3dgs-k8s-study"
    ManagedBy = "Terraform"
    Purpose   = "learning"
  }
}

output "repository_url" {
  value = aws_ecr_repository.api.repository_url
}