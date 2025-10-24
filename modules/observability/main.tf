# Observability Module - Prometheus and Grafana
# Provides monitoring and visualization for IVR solution

# Security Group for Grafana
resource "aws_security_group" "grafana" {
  name        = "${var.project_name}-grafana-sg"
  description = "Security group for Grafana"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
    description = "Grafana web interface"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-grafana-sg"
    }
  )
}

# Security Group for Prometheus
resource "aws_security_group" "prometheus" {
  name        = "${var.project_name}-prometheus-sg"
  description = "Security group for Prometheus"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 9090
    to_port         = 9090
    protocol        = "tcp"
    security_groups = [aws_security_group.grafana.id]
    description     = "Prometheus from Grafana"
  }

  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
    description = "Prometheus web interface"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-prometheus-sg"
    }
  )
}

# IAM role for EC2 instances
resource "aws_iam_role" "observability_role" {
  name = "${var.project_name}-observability-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM policy for CloudWatch metrics access
resource "aws_iam_role_policy" "cloudwatch_access" {
  name = "${var.project_name}-cloudwatch-access"
  role = aws_iam_role.observability_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics",
          "cloudwatch:PutMetricData",
          "ec2:DescribeInstances",
          "ec2:DescribeTags",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "observability_profile" {
  name = "${var.project_name}-observability-profile"
  role = aws_iam_role.observability_role.name
}

# Launch template for Prometheus
resource "aws_launch_template" "prometheus" {
  name_prefix   = "${var.project_name}-prometheus-"
  image_id      = var.ami_id
  instance_type = var.prometheus_instance_type

  iam_instance_profile {
    arn = aws_iam_instance_profile.observability_profile.arn
  }

  vpc_security_group_ids = [aws_security_group.prometheus.id]

  user_data = base64encode(templatefile("${path.module}/user-data-prometheus.sh", {
    aws_region   = var.aws_region
    project_name = var.project_name
  }))

  tag_specifications {
    resource_type = "instance"
    tags = merge(
      var.tags,
      {
        Name = "${var.project_name}-prometheus"
      }
    )
  }

  tags = var.tags
}

# Auto Scaling Group for Prometheus
resource "aws_autoscaling_group" "prometheus" {
  name                = "${var.project_name}-prometheus-asg"
  vpc_zone_identifier = var.private_subnet_ids
  desired_capacity    = 1
  max_size            = 2
  min_size            = 1

  launch_template {
    id      = aws_launch_template.prometheus.id
    version = "$Latest"
  }

  health_check_type         = "EC2"
  health_check_grace_period = 300

  tag {
    key                 = "Name"
    value               = "${var.project_name}-prometheus"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}

# Launch template for Grafana
resource "aws_launch_template" "grafana" {
  name_prefix   = "${var.project_name}-grafana-"
  image_id      = var.ami_id
  instance_type = var.grafana_instance_type

  iam_instance_profile {
    arn = aws_iam_instance_profile.observability_profile.arn
  }

  vpc_security_group_ids = [aws_security_group.grafana.id]

  user_data = base64encode(templatefile("${path.module}/user-data-grafana.sh", {
    aws_region     = var.aws_region
    project_name   = var.project_name
    prometheus_url = "http://prometheus.${var.project_name}.local:9090"
    admin_password = var.grafana_admin_password
  }))

  tag_specifications {
    resource_type = "instance"
    tags = merge(
      var.tags,
      {
        Name = "${var.project_name}-grafana"
      }
    )
  }

  tags = var.tags
}

# Auto Scaling Group for Grafana
resource "aws_autoscaling_group" "grafana" {
  name                = "${var.project_name}-grafana-asg"
  vpc_zone_identifier = var.private_subnet_ids
  desired_capacity    = 1
  max_size            = 2
  min_size            = 1

  launch_template {
    id      = aws_launch_template.grafana.id
    version = "$Latest"
  }

  target_group_arns         = [aws_lb_target_group.grafana.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  tag {
    key                 = "Name"
    value               = "${var.project_name}-grafana"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}

# Application Load Balancer for Grafana
resource "aws_lb" "grafana" {
  name               = "${var.project_name}-grafana-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.grafana_alb.id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-grafana-alb"
    }
  )
}

# Security Group for Grafana ALB
resource "aws_security_group" "grafana_alb" {
  name        = "${var.project_name}-grafana-alb-sg"
  description = "Security group for Grafana ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
    description = "HTTPS access to Grafana"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
    description = "HTTP access to Grafana"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-grafana-alb-sg"
    }
  )
}

# Target Group for Grafana
resource "aws_lb_target_group" "grafana" {
  name     = "${var.project_name}-grafana-tg"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/api/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = var.tags
}

# Listener for Grafana ALB (HTTP)
resource "aws_lb_listener" "grafana_http" {
  load_balancer_arn = aws_lb.grafana.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.grafana.arn
  }
}

# CloudWatch Log Group for Prometheus
resource "aws_cloudwatch_log_group" "prometheus" {
  name              = "/aws/observability/${var.project_name}/prometheus"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# CloudWatch Log Group for Grafana
resource "aws_cloudwatch_log_group" "grafana" {
  name              = "/aws/observability/${var.project_name}/grafana"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "prometheus_high_cpu" {
  alarm_name          = "${var.project_name}-prometheus-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors prometheus instance cpu utilization"
  alarm_actions       = var.alarm_actions

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.prometheus.name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "grafana_high_cpu" {
  alarm_name          = "${var.project_name}-grafana-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors grafana instance cpu utilization"
  alarm_actions       = var.alarm_actions

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.grafana.name
  }

  tags = var.tags
}