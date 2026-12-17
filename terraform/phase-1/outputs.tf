
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "EC2 public IPv4 address"
  value       = aws_instance.web.public_ip
}

output "application_url" {
  description = "Student application URL"
  value       = "http://${aws_instance.web.public_ip}"
}
