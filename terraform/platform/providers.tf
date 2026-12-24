# ------------------------------------------------------------------
# providers.tf: how Terraform connects to the EKS cluster
#
# We look up the cluster built in terraform/infra by its NAME,
# then log in with "aws eks get-token" (the same way kubectl does).
# No passwords or tokens are stored in code or in state.
# ------------------------------------------------------------------
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
      Component = "platform"
    }
  }
}

# Find the cluster's address and its certificate (public info, not secret)
data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

locals {
  cluster_host = data.aws_eks_cluster.this.endpoint
  cluster_ca   = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)

  # A fresh, short-lived (15 min) login token is fetched every time Terraform runs
  cluster_auth_args = ["eks", "get-token", "--cluster-name", var.cluster_name, "--region", var.region]
}

provider "kubernetes" {
  host                   = local.cluster_host
  cluster_ca_certificate = local.cluster_ca

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = local.cluster_auth_args
  }
}

provider "helm" {
  kubernetes = {
    host                   = local.cluster_host
    cluster_ca_certificate = local.cluster_ca

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = local.cluster_auth_args
    }
  }
}
