# ------------------------------------------------------------------
# versions.tf: providers for working INSIDE the Kubernetes cluster
#   aws        → looks up the cluster's address
#   helm       → installs charts (the Kubernetes "app store")
#   kubernetes → creates namespaces, service accounts, storage classes
# ------------------------------------------------------------------
terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.3"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.6"
    }
  }

  # Same S3 bucket as infra, but a DIFFERENT file (key), so the two
  # folders never overwrite each other's state.
  # The bucket name comes from backend.hcl (git-ignored), like in infra.
  backend "s3" {
    key          = "platform/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
