variable "aws_region" {
  description = "Région AWS cible (us-east-1 requis par config.js)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Préfixe de nommage des ressources"
  type        = string
  default     = "universite-prod"
}

variable "key_name" {
  description = "Nom de la paire de clés SSH existante sur AWS Academy"
  type        = string
  default     = "vockey"
}

variable "db_name" {
  description = "Nom de la base de données MySQL RDS"
  type        = string
  default     = "STUDENTS"
}

variable "db_username" {
  description = "Utilisateur principal MySQL RDS"
  type        = string
  default     = "nodeapp"
}

variable "db_password" {
  description = "Mot de passe MySQL RDS (stocké dans Secrets Manager)"
  type        = string
  default     = "student1234"
  sensitive   = true
}
