# ------------------------------------------------------------------
# variables.tf
# ------------------------------------------------------------------
variable "region" {
  description = "AWS region of the EKS cluster"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Short name used as a prefix and for tags"
  type        = string
  default     = "csi-demo"
}

variable "cluster_name" {
  description = "Name of the EKS cluster created in terraform/infra"
  type        = string
  default     = "csi-demo"
}

variable "rotation_poll_interval" {
  description = "How often the CSI driver checks Secrets Manager for changed secrets"
  type        = string
  default     = "30s" # the default is 2m; 30s makes the rotation demo quicker
}
