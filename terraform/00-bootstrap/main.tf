# ------------------------------------------------------------------
# main.tf: the S3 bucket that stores Terraform state (Bonus A)
#
# "State" = Terraform's notebook of everything it has created.
# We keep it in S3 so it is:
#   🔒 encrypted        📜 versioned (undo mistakes)
#   🚫 never public     🔐 only reachable over HTTPS
# ------------------------------------------------------------------

# Look up our own AWS account number (used to make the bucket name unique,
# because S3 bucket names must be unique across ALL of AWS worldwide).
data "aws_caller_identity" "current" {}

locals {
  state_bucket_name = "${var.project}-tfstate-${data.aws_caller_identity.current.account_id}"
}

# 1) The bucket itself
resource "aws_s3_bucket" "tfstate" {
  bucket = local.state_bucket_name

  # Safety: Terraform refuses to delete the bucket while it still holds files.
  # This protects your state from an accidental "terraform destroy".
  force_destroy = false

  # Checkov flags a few extras that big companies use. We skip them on purpose
  # and write down WHY, so every exception is documented:
  # checkov:skip=CKV_AWS_18: Access logging needs a second bucket; overkill for a single-user demo
  # checkov:skip=CKV_AWS_144: Cross-region replication doubles cost; versioning already protects state
  # checkov:skip=CKV_AWS_145: Project scope uses SSE-S3 (AWS-managed encryption) instead of a custom KMS key
  # checkov:skip=CKV2_AWS_62: Event notifications are not needed for a state bucket
}

# 2) Versioning: every change to the state keeps the old copy (like "undo" history)
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 3) Encryption: every file is encrypted automatically when saved
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256" # SSE-S3: AWS manages the encryption key
    }
  }
}

# 4) Block ALL public access: nobody on the internet can ever read the bucket
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 5) Turn off old-style ACL permissions; only IAM policies control access
resource "aws_s3_bucket_ownership_controls" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# 6) Bucket policy: refuse any request that is NOT using HTTPS (encryption in transit)
data "aws_iam_policy_document" "tfstate" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      aws_s3_bucket.tfstate.arn,
      "${aws_s3_bucket.tfstate.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  policy = data.aws_iam_policy_document.tfstate.json

  # Apply the public-access block first, then the policy
  depends_on = [aws_s3_bucket_public_access_block.tfstate]
}

# 7) Lifecycle: tidy up so old versions don't pile up forever (saves money)
resource "aws_s3_bucket_lifecycle_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    id     = "expire-old-state-versions"
    status = "Enabled"

    filter {} # apply to every file in the bucket

    # Old (replaced) versions of the state are deleted after 90 days
    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    # Unfinished uploads are cleaned up after 7 days
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  # Versioning must be on before lifecycle rules for versions make sense
  depends_on = [aws_s3_bucket_versioning.tfstate]
}
