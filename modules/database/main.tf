# Create DB subnet group using the dedicated database subnets
resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-db-subnet-group"
  description = "Database subnet group for ${var.project_name}"
  subnet_ids  = var.subnet_ids

  tags = {
    Name        = "${var.project_name}-db-subnet-group"
    Environment = var.environment
  }
}

# Create DB parameter group for optimized performance
resource "aws_db_parameter_group" "main" {
  name        = "${var.project_name}-db-parameter-group"
  family      = var.db_parameter_group_family
  description = "Parameter group for ${var.project_name} database"

  # Parameters optimized for IVR database workloads
  parameter {
    name  = "max_connections"
    value = var.db_max_connections
  }

  tags = {
    Name        = "${var.project_name}-parameter-group"
    Environment = var.environment
  }
}

# Create RDS instance
resource "aws_db_instance" "main" {
  identifier                            = "${var.project_name}-db"
  engine                                = var.db_engine
  engine_version                        = var.db_engine_version
  instance_class                        = var.db_instance_class
  allocated_storage                     = var.db_allocated_storage
  max_allocated_storage                 = var.db_max_allocated_storage
  storage_type                          = "gp3"
  storage_throughput                    = 125  # For gp3, minimum for good performance
  storage_encrypted                     = true # Important for payment data
  db_name                               = var.db_name
  username                              = var.db_username
  password                              = var.db_password
  db_subnet_group_name                  = aws_db_subnet_group.main.name
  parameter_group_name                  = aws_db_parameter_group.main.name
  vpc_security_group_ids                = [var.security_group_id]
  multi_az                              = var.multi_az
  backup_retention_period               = var.backup_retention_period
  backup_window                         = "03:00-04:00"
  maintenance_window                    = "Mon:04:00-Mon:05:00"
  skip_final_snapshot                   = var.environment == "dev" ? true : false
  final_snapshot_identifier             = "${var.project_name}-db-final-snapshot"
  deletion_protection                   = var.environment == "prod" ? true : false
  copy_tags_to_snapshot                 = true
  performance_insights_enabled          = true
  performance_insights_retention_period = 7

  # Enable monitoring
  monitoring_interval = 60
  monitoring_role_arn = aws_iam_role.rds_monitoring_role.arn

  tags = {
    Name        = "${var.project_name}-db"
    Environment = var.environment
  }
}

# Create IAM role for RDS enhanced monitoring
resource "aws_iam_role" "rds_monitoring_role" {
  name = "${var.project_name}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        },
        Effect = "Allow"
      }
    ]
  })
}

# Attach the policy for RDS enhanced monitoring
resource "aws_iam_role_policy_attachment" "rds_monitoring_attachment" {
  role       = aws_iam_role.rds_monitoring_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}