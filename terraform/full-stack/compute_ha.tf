data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Application Load Balancer public
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]
  depends_on         = [aws_internet_gateway.igw]

  tags = {
    Name = "${var.project_name}-alb"
  }
}

resource "aws_lb_target_group" "web" {
  name     = "${var.project_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# Launch Template pour l'Auto Scaling Group (lit Mydbsecret via LabInstanceProfile)
resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-lt-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  key_name      = var.key_name

  iam_instance_profile {
    name = "LabInstanceProfile"
  }

  vpc_security_group_ids = [aws_security_group.app_sg.id]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional"
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash -xe
    apt update -y
    apt install -y nodejs npm unzip wget mysql-client

    wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-200-ACCAP1-1-91571/1-lab-capstone-project-1/code.zip -P /home/ubuntu
    cd /home/ubuntu
    unzip -o code.zip -x "resources/codebase_partner/node_modules/*"
    cd /home/ubuntu/resources/codebase_partner
    npm install --omit=dev
    npm install aws-sdk

    # Initialise la table students sur RDS si elle n'existe pas encore
    for i in $(seq 1 15); do
      mysql -h "${aws_db_instance.mysql.address}" -u "${var.db_username}" -p"${var.db_password}" "${var.db_name}" -e "
        CREATE TABLE IF NOT EXISTS students(
          id INT NOT NULL AUTO_INCREMENT,
          name VARCHAR(255) NOT NULL,
          address VARCHAR(255) NOT NULL,
          city VARCHAR(255) NOT NULL,
          state VARCHAR(255) NOT NULL,
          email VARCHAR(255) NOT NULL,
          phone VARCHAR(100) NOT NULL,
          PRIMARY KEY (id)
        );" && break
      sleep 5
    done

    cat <<'SERVICE' > /etc/systemd/system/student-app.service
    [Unit]
    Description=Student Admissions Node.js App (Secrets Manager -> RDS)
    After=network.target

    [Service]
    Type=simple
    WorkingDirectory=/home/ubuntu/resources/codebase_partner
    Environment=APP_PORT=80
    ExecStart=/usr/bin/node /home/ubuntu/resources/codebase_partner/index.js
    Restart=always
    RestartSec=3

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable student-app
    systemctl start student-app
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-web-asg"
    }
  }

  depends_on = [aws_secretsmanager_secret_version.db_secret_val]
}

# Auto Scaling Group (min 2, desired 2, max 4 sur 2 AZ)
resource "aws_autoscaling_group" "web" {
  name                = "${var.project_name}-asg"
  desired_capacity    = 2
  min_size            = 2
  max_size            = 4
  vpc_zone_identifier = [aws_subnet.public_1.id, aws_subnet.public_2.id]
  target_group_arns   = [aws_lb_target_group.web.arn]
  health_check_type   = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-web-asg"
    propagate_at_launch = true
  }
}

# Politique de mise à l'échelle automatique sur le CPU (cible 50%)
resource "aws_autoscaling_policy" "cpu_target" {
  name                   = "${var.project_name}-cpu-policy"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50.0
  }
}
