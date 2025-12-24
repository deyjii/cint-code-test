resource "aws_security_group" "rds_sg" {
  name   = "${var.name}-db-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  tags = local.tags
}

resource "aws_db_subnet_group" "db" {
  name       = "${var.name}-db-subnet"
  subnet_ids = aws_subnet.private[*].id

  tags = local.tags
}

resource "aws_db_instance" "app_db" {
  identifier     = "${var.name}-db"
  engine         = "mysql"
  instance_class = "db.t3.micro"

  db_name  = var.db_name
  username = var.db_username
  password = data.aws_secretsmanager_secret_version.db_password.secret_string

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible    = false
  multi_az               = true
  allocated_storage      = 20
  skip_final_snapshot    = true

  tags = local.tags

  lifecycle {
    ignore_changes = [
      password
    ]
  }
}