# ------------------------------------------------------------------
# variables.tf
# Inputs we can change without editing the main code.
# Each has a default, so you don't need to type anything.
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
