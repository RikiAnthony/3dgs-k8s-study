provider "aws" {
  region = "ap-northeast-1"

  default_tags {
    tags = {
      Project     = "3dgs-k8s-study"
      Environment = "learning"
      ManagedBy   = "Terraform"
    }
  }
}

provider "kubernetes" {
  host = aws_eks_cluster.main.endpoint

  cluster_ca_certificate = base64decode(
    aws_eks_cluster.main.certificate_authority[0].data
  )

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"

    args = [
      "eks",
      "get-token",
      "--cluster-name",
      aws_eks_cluster.main.name,
      "--region",
      "ap-northeast-1",
      "--profile",
      "terraform-learning-tf"
    ]
  }
}

provider "helm" {
  kubernetes = {
    host = aws_eks_cluster.main.endpoint

    cluster_ca_certificate = base64decode(
      aws_eks_cluster.main.certificate_authority[0].data
    )

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"

      args = [
        "eks",
        "get-token",
        "--cluster-name",
        aws_eks_cluster.main.name,
        "--region",
        "ap-northeast-1",
        "--profile",
        "terraform-learning-tf"
      ]
    }
  }
}