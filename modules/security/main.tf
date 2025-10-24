# Application security group
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Security group for IVR application servers"
  vpc_id      = var.vpc_id

  # Allow incoming SSH from specified IP ranges
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  # Allow incoming HTTP from load balancer security group
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.lb_sg.id]
  }

  # Allow incoming HTTPS from load balancer security group
  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.lb_sg.id]
  }

  # Additional ports for IVR applications (typical SIP/RTP ports)
  ingress {
    from_port   = 5060
    to_port     = 5061
    protocol    = "tcp"
    description = "SIP ports"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  ingress {
    from_port   = 5060
    to_port     = 5061
    protocol    = "udp"
    description = "SIP ports"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  ingress {
    from_port   = 10000
    to_port     = 20000
    protocol    = "udp"
    description = "RTP/RTCP media ports"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-app-sg"
    Environment = var.environment
  }
}

# Load balancer security group
resource "aws_security_group" "lb_sg" {
  name        = "${var.project_name}-lb-sg"
  description = "Security group for load balancer"
  vpc_id      = var.vpc_id

  # Allow incoming HTTP from specified IP ranges
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  # Allow incoming HTTPS from specified IP ranges
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  # Allow SIP traffic for IVR system
  ingress {
    from_port   = 5060
    to_port     = 5061
    protocol    = "tcp"
    description = "SIP ports"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  ingress {
    from_port   = 5060
    to_port     = 5061
    protocol    = "udp"
    description = "SIP ports"
    cidr_blocks = var.allowed_ip_cidr_blocks
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-lb-sg"
    Environment = var.environment
  }
}

# Database security group
resource "aws_security_group" "db_sg" {
  name        = "${var.project_name}-db-sg"
  description = "Security group for database"
  vpc_id      = var.vpc_id

  # Allow incoming MySQL/PostgreSQL from application security group
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
    description     = "MySQL access from application servers"
  }

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
    description     = "PostgreSQL access from application servers"
  }

  # For maintenance access (tightly restricted)
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = var.db_maintenance_cidr_blocks
    description = "MySQL maintenance access"
  }

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.db_maintenance_cidr_blocks
    description = "PostgreSQL maintenance access"
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-db-sg"
    Environment = var.environment
  }
}