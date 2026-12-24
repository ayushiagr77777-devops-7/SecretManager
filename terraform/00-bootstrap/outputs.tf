# ------------------------------------------------------------------
# outputs.tf
# Values printed after "terraform apply". We need the bucket name
# in Level 2 to tell the other folders where to store their state.
# ------------------------------------------------------------------
output "state_bucket_name" {
  description = "Name of the S3 bucket that stores Terraform state"
  value       = aws_s3_bucket.tfstate.bucket
}

output "region" {
  description = "Region of the state bucket"
  value       = var.region
}
