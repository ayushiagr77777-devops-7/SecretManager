# ------------------------------------------------------------------
# providers.tf: AWS region and tags added to every resource
# Login comes from "aws configure"; never put keys in code.
# ------------------------------------------------------------------
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
      Component = "infra"
    }
  }
}
