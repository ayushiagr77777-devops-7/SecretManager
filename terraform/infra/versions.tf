# ------------------------------------------------------------------
# versions.tf: Terraform version, providers, and WHERE state is stored
# ------------------------------------------------------------------
terraform {
  # 1.11+ is required for "write-only" arguments (secret_string_wo below)
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    # "random" generates passwords for us, so no human ever types one
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7" # 3.7+ supports "ephemeral" passwords (never saved to state)
    }
  }

  # ----------------------------------------------------------------
  # Remote state in S3 (Bonus A)
  # ----------------------------------------------------------------
  # The bucket NAME is not written here on purpose: it contains your AWS
  # account number, and this repo is public. It is passed in at init time
  # from the file "backend.hcl" (git-ignored). See the Level 2 steps.
  backend "s3" {
    key          = "infra/terraform.tfstate" # path of the state file inside the bucket
    region       = "us-east-1"
    encrypt      = true # encrypt the state file in S3
    use_lockfile = true # lock file in S3 stops two "apply" runs at the same time
  }
}
