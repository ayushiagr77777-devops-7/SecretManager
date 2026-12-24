# ------------------------------------------------------------------
# versions.tf
# Which Terraform version and which "plugins" (providers) we need.
# A provider is the plugin that lets Terraform talk to a service (AWS).
# ------------------------------------------------------------------
terraform {
  # 1.11+ is needed later for "write-only" secrets (passwords never stored in state)
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # any 6.x version, but not 7.0 (avoids surprise breaking changes)
    }
  }

  # NOTE: no "backend" block here on purpose.
  # This folder CREATES the S3 bucket, so it can't store its own state
  # in that bucket. Its state stays on your laptop (terraform.tfstate).
  # It contains no secrets: only the bucket's name and settings.
}
