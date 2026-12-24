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
