terraform {
  required_version = "~> 1.16.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9.0"
    }
  }
}

provider "local" {}

resource "local_file" "study_note" {
  filename        = "${path.module}/terraform-created.txt"
  file_permission = "0644"

  content = <<-EOT
    This file was created by Terraform.
    Project: 3dgs-k8s-study
    Environment: local
  EOT
}

output "created_file_path" {
  description = "Terraformが作成したファイルのパス"
  value       = local_file.study_note.filename
}