
# DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name = "${lower(local.name_prefix)}-db-subnet-group"

  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  tags = {
    name = "${lower(local.name_prefix)}-db-subnet-group"
  }
}

# RDS MySQL instance
resource "aws_db_instance" "main" {
  identifier = "student-admissions-db"

  engine         = "mysql"
  engine_version = "8.0"

  instance_class    = var.db_instance_class
  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period = 1

  auto_minor_version_upgrade = true
  apply_immediately          = true

  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "${local.name_prefix}-MySQL"
  }
}
