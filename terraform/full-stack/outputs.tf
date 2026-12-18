output "alb_url" {
  description = "URL publique de l'Application Load Balancer"
  value       = "http://${aws_lb.main.dns_name}"
}

output "students_url" {
  description = "URL directe de la liste des étudiants (RDS via Secrets Manager)"
  value       = "http://${aws_lb.main.dns_name}/students/"
}

output "rds_endpoint" {
  description = "Endpoint privé Amazon RDS MySQL"
  value       = aws_db_instance.mysql.address
}

output "asg_name" {
  description = "Nom de l'Auto Scaling Group"
  value       = aws_autoscaling_group.web.name
}

output "vpc_id" {
  description = "ID du VPC"
  value       = aws_vpc.main.id
}
