
# Generate a secure database password
resource "random_password" "db_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Create Secrets Manager secret
resource "aws_secretsmanager_secret" "db_credentials" {
  name        = "${local.name_prefix}-DB-Credentials"
  description = "Credentials for Student Admissions RDS database"

  tags = {
    Name = "${local.name_prefix}-DB-Secret"
  }
}

# Store database credentials as JSON
resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id

  secret_string = jsonencode({
    engine   = "mysql"
    host     = aws_db_instance.main.address
    port     = aws_db_instance.main.port
    dbname   = var.db_name
    username = var.db_username
    password = random_password.db_password.result
  })
}
