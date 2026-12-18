resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/universite/${var.project_name}-app"
  retention_in_days = 7
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.project_name}-asg-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "Alerte CPU > 70% sur l'Auto Scaling Group"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web.name
  }
}
