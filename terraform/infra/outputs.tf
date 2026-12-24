# ------------------------------------------------------------------
# outputs.tf: useful values printed after apply
# Only the secret's NAME and ARN (its address), never its value!
# ------------------------------------------------------------------
output "mysql_app_secret_name" {
  description = "Name of the MySQL app secret in Secrets Manager"
  value       = aws_secretsmanager_secret.mysql_app.name
}

output "mysql_app_secret_arn" {
  description = "ARN (full AWS address) of the MySQL app secret"
  value       = aws_secretsmanager_secret.mysql_app.arn
}

# --- Cluster outputs ---
output "cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "configure_kubectl" {
  description = "Run this command to connect kubectl to the cluster"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "mysql_root_secret_name" {
  description = "Name of the MySQL root secret in Secrets Manager"
  value       = aws_secretsmanager_secret.mysql_root.name
}
