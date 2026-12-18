
variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "student-admissions"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "phase-2"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.1.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
  default     = "10.1.1.0/24"
}

variable "private_subnet_1_cidr" {
  description = "First private subnet CIDR"
  type        = string
  default     = "10.1.2.0/24"
}

variable "private_subnet_2_cidr" {
  description = "Second private subnet CIDR"
  type        = string
  default     = "10.1.3.0/24"
}

variable "availability_zone_1" {
  description = "First availability zone"
  type        = string
  default     = "us-east-1a"
}

variable "availability_zone_2" {
  description = "Second availability zone"
  type        = string
  default     = "us-east-1b"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair"
  type        = string
  default     = "vockey"
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to connect through SSH"
  type        = list(string)
  default = [
    "185.13.180.223/32",
    "84.14.241.122/32"
  ]
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "STUDENTS"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "dbadmin"
}
