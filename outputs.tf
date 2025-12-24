output "alb_dns_name" {
  value = aws_lb.app_lb.dns_name
}

output "database_endpoint" {
  value       = aws_db_instance.app_db.endpoint
  description = "Database Endpoint"
  sensitive   = true
}

output "secret_arn" {
  value = aws_secretsmanager_secret.db_password.arn
}

output "ssh_key_secret_arn" {
  value       = aws_secretsmanager_secret.ssh_private_key.arn
  description = "ARN of the Secrets Manager secret containing the private SSH key"
  sensitive   = true
}