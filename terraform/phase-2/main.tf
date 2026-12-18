
locals {
  name_prefix = "StudentApp-Phase2"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Phase       = "Phase-2"
  }
}
