resource "tls_private_key" "ec2_ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated_key" {
  key_name   = "${var.name}-key"
  public_key = tls_private_key.ec2_ssh.public_key_openssh
}

resource "aws_secretsmanager_secret" "ssh_private_key" {
  name = "${var.name}-ssh-key1"
}

resource "aws_secretsmanager_secret_version" "ssh_private_key" {
  secret_id     = aws_secretsmanager_secret.ssh_private_key.id
  secret_string = tls_private_key.ec2_ssh.private_key_pem
}

resource "aws_secretsmanager_secret" "db_password" {
  name = "${var.name}/db-password1"
}

resource "random_password" "db_password" {
  length  = 16
  special = false
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = random_password.db_password.result
}