# ------------------------------------------------------------------
# secrets.tf: secrets stored in AWS Secrets Manager
#
# THE IMPORTANT TRICK: the password is never saved anywhere readable
#   1. "ephemeral" random_password → generated in memory, NOT saved in state
#   2. "secret_string_wo" (write-only) → sent to AWS once, NOT saved in state
# Result: the password exists ONLY inside AWS Secrets Manager.
# Nobody typed it, it's not in git, and it's not in the Terraform state file.
# ------------------------------------------------------------------

# Step 1: generate a strong random password (in memory only)
ephemeral "random_password" "mysql_app" {
  length           = 32
  special          = true
  override_special = "-_" # only "safe" symbols: no quotes, $ or / that break shells or SQL
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
}

# Step 2: create the secret "box" in Secrets Manager (empty at first)
resource "aws_secretsmanager_secret" "mysql_app" {
  name        = "${var.project}/mysql/app"
  description = "MySQL credentials WordPress uses to connect to the database"

  # 0 = delete immediately on "terraform destroy" (normally AWS waits 7-30 days).
  # Handy for a demo you rebuild often. In production you'd keep the waiting period.
  recovery_window_in_days = 0

  # Documented exceptions for checkov:
  # checkov:skip=CKV_AWS_149: Project scope uses the AWS-managed key (aws/secretsmanager), not a custom KMS key
  # checkov:skip=CKV2_AWS_57: Rotation is done by our own zero-downtime script (Level 8), not a Lambda
}

# Step 3: put the username + password inside the box (write-only!)
resource "aws_secretsmanager_secret_version" "mysql_app" {
  secret_id = aws_secretsmanager_secret.mysql_app.id

  # Stored as JSON. Later, the CSI driver picks out each field as its own file.
  secret_string_wo = jsonencode({
    username = var.mysql_app_username
    password = ephemeral.random_password.mysql_app.result
    database = var.mysql_database
  })

  # Terraform can't "see" a write-only value, so it uses this number to know
  # WHEN to send a new one. Same number = leave the secret alone.
  secret_string_wo_version = var.mysql_app_password_version
}

# ==================================================================
# MySQL ROOT (admin) password: Level 6
# Same pattern: generated in memory, written once, never in state.
# Only MySQL itself may read this one (see mysql-role in iam.tf).
# ==================================================================
ephemeral "random_password" "mysql_root" {
  length           = 32
  special          = true
  override_special = "-_"
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
}

resource "aws_secretsmanager_secret" "mysql_root" {
  name                    = "${var.project}/mysql/root"
  description             = "MySQL root (admin) password: readable ONLY by the MySQL pod"
  recovery_window_in_days = 0

  # checkov:skip=CKV_AWS_149: Project scope uses the AWS-managed key (aws/secretsmanager), not a custom KMS key
  # checkov:skip=CKV2_AWS_57: Root password is rotated manually with the same dual-password approach as the app user
}

resource "aws_secretsmanager_secret_version" "mysql_root" {
  secret_id = aws_secretsmanager_secret.mysql_root.id

  secret_string_wo = jsonencode({
    password = ephemeral.random_password.mysql_root.result
  })
  secret_string_wo_version = var.mysql_root_password_version
}
