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

# --- EKS cluster settings ---
variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.37"
}

variable "node_instance_type" {
  description = "EC2 machine size for the worker nodes"
  type        = string
  default     = "t3.medium" # 2 CPU, 4 GB RAM: enough for MySQL + WordPress
}

# Your own IP address, so ONLY you can reach the cluster's API with kubectl.
# No default on purpose: you set it in terraform.tfvars (git-ignored).
variable "api_allowed_cidrs" {
  description = "IP ranges allowed to reach the EKS API, e.g. [\"203.0.113.25/32\"]"
  type        = list(string)

  # Safety check: refuse "the whole internet"
  validation {
    condition     = !contains(var.api_allowed_cidrs, "0.0.0.0/0")
    error_message = "0.0.0.0/0 would open the cluster API to the whole internet. Use your own IP with /32."
  }

  # Safety check: every entry must be a valid IP range
  validation {
    condition     = alltrue([for c in var.api_allowed_cidrs : can(cidrhost(c, 0))])
    error_message = "Each entry must be a valid CIDR, e.g. \"203.0.113.25/32\"."
  }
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

variable "mysql_root_password_version" {
  description = "Increase this number to make Terraform generate and store a new MySQL root password"
  type        = number
  default     = 1
}
