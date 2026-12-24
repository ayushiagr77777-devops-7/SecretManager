# ------------------------------------------------------------------
# outputs.tf
# ------------------------------------------------------------------
output "csi_driver_version" {
  description = "Installed Secrets Store CSI Driver chart version"
  value       = helm_release.secrets_store_csi_driver.version
}

output "aws_provider_version" {
  description = "Installed AWS provider (ASCP) chart version"
  value       = helm_release.secrets_provider_aws.version
}

output "namespaces" {
  description = "Namespaces created for the apps"
  value       = [kubernetes_namespace_v1.db.metadata[0].name, kubernetes_namespace_v1.wordpress.metadata[0].name]
}
