# Phase 7 - Surveillance CloudWatch (a mettre dans universite-infra/phase7-monitoring/)
# Dashboard + 3 alarmes : CPU de l'ASG, erreurs 5xx de l'ALB, CPU de RDS.
# Les noms viennent des sorties de Terraform d'Ayoub (ASG, ALB, RDS).
# Learner Lab : CloudWatch est autorise. Pas d'action SNS par defaut (souvent bloque) -> alarmes visibles en console.

variable "region"        { default = "us-east-1" }
variable "asg_name"      { description = "aws_autoscaling_group.xxx.name" }
variable "alb_arn_suffix" { description = "aws_lb.xxx.arn_suffix (ex: app/universite-alb/abc123)" }
variable "tg_arn_suffix" { description = "aws_lb_target_group.xxx.arn_suffix" }
variable "rds_id"        { description = "aws_db_instance.xxx.identifier" }

resource "aws_cloudwatch_dashboard" "universite" {
  dashboard_name = "universite-dashboard"
  dashboard_body = jsonencode({
    widgets = [
      { type = "metric", x = 0, y = 0, width = 12, height = 6, properties = {
          title = "CPU moyen des EC2 de l'ASG", region = var.region, stat = "Average", period = 60,
          metrics = [["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", var.asg_name]] } },
      { type = "metric", x = 12, y = 0, width = 12, height = 6, properties = {
          title = "Nombre d'instances dans l'ASG", region = var.region, stat = "Average", period = 60,
          metrics = [["AWS/AutoScaling", "GroupInServiceInstances", "AutoScalingGroupName", var.asg_name]] } },
      { type = "metric", x = 0, y = 6, width = 12, height = 6, properties = {
          title = "ALB : requetes et erreurs 5xx", region = var.region, stat = "Sum", period = 60,
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix]] } },
      { type = "metric", x = 12, y = 6, width = 12, height = 6, properties = {
          title = "ALB : cibles saines / temps de reponse", region = var.region, stat = "Average", period = 60,
          metrics = [
            ["AWS/ApplicationELB", "HealthyHostCount", "TargetGroup", var.tg_arn_suffix, "LoadBalancer", var.alb_arn_suffix],
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix]] } },
      { type = "metric", x = 0, y = 12, width = 12, height = 6, properties = {
          title = "RDS : CPU et connexions", region = var.region, stat = "Average", period = 60,
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_id],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.rds_id]] } }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "asg_cpu_haut" {
  alarm_name          = "universite-asg-cpu-haut"
  alarm_description   = "CPU moyen de l'ASG > 70% pendant 2 min"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  dimensions          = { AutoScalingGroupName = var.asg_name }
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 2
  threshold           = 70
  comparison_operator = "GreaterThanThreshold"
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "universite-alb-erreurs-5xx"
  alarm_description   = "Plus de 10 erreurs 5xx par minute derriere l'ALB"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  dimensions          = { LoadBalancer = var.alb_arn_suffix }
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 10
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu_haut" {
  alarm_name          = "universite-rds-cpu-haut"
  alarm_description   = "CPU RDS > 80% pendant 5 min"
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  dimensions          = { DBInstanceIdentifier = var.rds_id }
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 5
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
}
