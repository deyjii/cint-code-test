data "aws_availability_zones" "current" {}

data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id

  depends_on = [aws_secretsmanager_secret_version.db_password]
}