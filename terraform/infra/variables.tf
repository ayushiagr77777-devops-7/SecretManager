# ------------------------------------------------------------------
# variables.tf: settings you can change without touching main code
# ------------------------------------------------------------------
variable "region" {
  description = "AWS region where everything is created"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Short name used as a prefix for all resource names"
  type        = string
  default     = "csi-demo"
}

# --- Database settings (the username is not secret, the password is) ---
variable "mysql_app_username" {
  description = "MySQL user that WordPress logs in with"
  type        = string
  default     = "wpuser"
}

variable "mysql_database" {
  description = "Name of the MySQL database WordPress uses"
  type        = string
  default     = "wordpress"
}

# --- Password "version" number ---
# Terraform only sends a NEW password to Secrets Manager when this number changes.
# Want Terraform to generate a fresh password? Change 1 → 2 and run apply.
# (Day-to-day rotation is done by our script in Level 8 instead.)
variable "mysql_app_password_version" {
  description = "Increase this number to make Terraform generate and store a new app password"
  type        = number
  default     = 1
}
