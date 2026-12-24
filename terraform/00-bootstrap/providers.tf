# ------------------------------------------------------------------
# providers.tf
# Tells the AWS provider which region to work in.
# Login details come from "aws configure" (never written in code!).
# ------------------------------------------------------------------
provider "aws" {
  region = var.region

  # These tags are added automatically to EVERY resource we create.
  # Tags make it easy to find (and pay attention to) our project's resources.
  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
      Component = "bootstrap"
    }
  }
}
