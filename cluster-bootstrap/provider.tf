terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  backend "local" {
    path = "terraform.tfstate"
  }

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "3.3.0"
    }
  }
}

locals {
  cluster_ca_certificate = base64decode(var.eks_cluster_certificate_authority_data)
  
  eks_token_args = [
    "eks",
    "get-token",
    "--cluster-name",
    var.eks_cluster_name,
    "--region",
    var.aws_region
  ]

}

provider "helm" {
  kubernetes = {
    host                   = var.eks_cluster_endpoint
    cluster_ca_certificate = local.cluster_ca_certificate

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = local.eks_token_args
    }
  }
}
