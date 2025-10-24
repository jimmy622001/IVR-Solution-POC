# AWS Provider Configuration
provider "aws" {
  region = var.region
}

# Remote backend configuration (uncomment and configure when ready)
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Uncomment for production use
  # backend "s3" {
  #   bucket         = "${var.project_name}-terraform-state"
  #   key            = "${var.environment}/terraform.tfstate"
  #   region         = var.region
  #   dynamodb_table = "${var.project_name}-terraform-lock"
  #   encrypt        = true
  # }
}

# S3 bucket for IVR audio prompts, configurations, etc.
resource "aws_s3_bucket" "assets" {
  bucket = "${var.project_name}-assets-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-assets"
    Environment = var.environment
  }
}

# S3 bucket versioning
resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 bucket public access block
resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 bucket for IVR recordings (e.g., call recordings)
resource "aws_s3_bucket" "recordings" {
  bucket = "${var.project_name}-recordings-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-recordings"
    Environment = var.environment
  }
}

# S3 bucket versioning for recordings
resource "aws_s3_bucket_versioning" "recordings" {
  bucket = aws_s3_bucket.recordings.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket server-side encryption for recordings
resource "aws_s3_bucket_server_side_encryption_configuration" "recordings" {
  bucket = aws_s3_bucket.recordings.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 bucket public access block for recordings
resource "aws_s3_bucket_public_access_block" "recordings" {
  bucket = aws_s3_bucket.recordings.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# S3 Bucket for backups
resource "aws_s3_bucket" "backups" {
  bucket = "${var.project_name}-backups-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-backups"
    Environment = var.environment
  }
}

# S3 bucket server-side encryption for backups
resource "aws_s3_bucket_server_side_encryption_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 bucket public access block for backups
resource "aws_s3_bucket_public_access_block" "backups" {
  bucket = aws_s3_bucket.backups.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Get current AWS account ID
data "aws_caller_identity" "current" {}

# Generate random string for unique bucket names
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}

# VPC Module
module "vpc" {
  source               = "./modules/vpc"
  region               = var.region
  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnets_cidr  = var.public_subnets_cidr
  private_subnets_cidr = var.private_subnets_cidr
  db_subnets_cidr      = var.db_subnets_cidr
  availability_zones   = var.availability_zones
}

# Security Module
module "security" {
  source                     = "./modules/security"
  project_name               = var.project_name
  environment                = var.environment
  vpc_id                     = module.vpc.vpc_id
  allowed_ip_cidr_blocks     = var.allowed_ip_cidr_blocks
  db_maintenance_cidr_blocks = [var.vpc_cidr] # Restrict DB maintenance access
}

# Database Module
module "database" {
  source                   = "./modules/database"
  project_name             = var.project_name
  environment              = var.environment
  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.db_subnet_ids
  security_group_id        = module.security.db_security_group_id
  db_instance_class        = var.db_instance_class
  db_allocated_storage     = 20
  db_max_allocated_storage = 100
  db_name                  = var.db_name
  db_username              = var.db_username
  db_password              = var.db_password
  multi_az                 = var.environment != "dev" # Enable multi-AZ for non-dev environments
  backup_retention_period  = var.backup_retention_period
}

# Load Balancer Module
module "loadbalancer" {
  source            = "./modules/loadbalancer"
  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  security_group_id = module.security.lb_security_group_id
  instance_ids      = module.compute.instance_ids
  # certificate_arn  = var.certificate_arn # Uncomment and provide ARN when available
}

# Compute Module for Legacy IVR Application
module "compute" {
  source            = "./modules/compute"
  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  subnet_ids        = module.vpc.private_subnet_ids
  security_group_id = module.security.app_security_group_id
  instance_type     = var.instance_type
  key_name          = var.key_name
  ami_id            = var.ami_id
  db_host           = module.database.db_host
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  min_capacity      = var.min_capacity
  max_capacity      = var.max_capacity
  desired_capacity  = var.desired_capacity
  root_volume_size  = 30
  target_group_arns = module.loadbalancer.target_group_arns
}

# Storage Module for IVR assets, recordings, and backups
module "storage" {
  source             = "./modules/storage"
  project_name       = var.project_name
  environment        = var.environment
  days_to_glacier    = 90  # Archive recordings after 90 days
  days_to_expiration = 365 # Delete recordings after 1 year
}

# CloudWatch Monitoring Module
module "monitoring" {
  source                  = "./modules/monitoring"
  project_name            = var.project_name
  environment             = var.environment
  region                  = var.region
  instance_ids            = module.compute.instance_ids
  db_instance_id          = module.database.db_instance_id
  load_balancer_name      = split("/", module.loadbalancer.load_balancer_arn)[1]
  db_connection_threshold = 80
  alert_emails            = ["admin@example.com"] # Replace with actual email addresses
}

# Amazon Connect for IVR
module "connect" {
  source = "./modules/connect"

  connect_instance_name  = "${var.project_name}-${var.environment}"
  time_zone              = var.time_zone
  contact_flow_content   = var.contact_flow_content
  provision_phone_number = var.provision_phone_number
  phone_country_code     = var.phone_country_code
}

# Amazon Lex for Conversational IVR
module "lex" {
  source = "./modules/lex"

  bot_name   = "${var.project_name}Bot-${var.environment}"
  bot_locale = var.bot_locale
}

# AWS Bedrock for Enhanced AI Capabilities
module "bedrock" {
  source = "./modules/bedrock"

  project_name       = var.project_name
  aws_region         = var.region
  log_retention_days = 30

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Amazon Polly for Text-to-Speech
module "polly" {
  source = "./modules/polly"

  create_tts_bucket = true
  tts_bucket_name   = "${var.project_name}-tts-${var.environment}-${random_string.bucket_suffix.result}"
  environment       = var.environment
}

# AWS Lambda for Backend Logic
module "lambda" {
  source = "./modules/lambda"

  lambda_zip_path      = var.lambda_zip_path
  payment_gateway_url  = var.payment_gateway_url
  connect_instance_arn = module.connect.connect_instance_arn
  lex_bot_arn          = "arn:aws:lex:${var.region}:${data.aws_caller_identity.current.account_id}:bot/${module.lex.bot_id}"
  db_host              = module.database.db_host
  db_port              = module.database.db_port
  db_name              = var.db_name
}

# Payment Integration with PCI DSS focus
module "payment" {
  source = "./modules/payment"

  vpc_id                     = module.vpc.vpc_id
  allowed_security_group_ids = [module.security.app_security_group_id]
  aws_account_id             = data.aws_caller_identity.current.account_id
  environment                = var.environment
  lambda_role_arn            = module.lambda.lambda_role_arn
}

# Observability Module - Prometheus and Grafana
module "observability" {
  source = "./modules/observability"

  project_name               = var.project_name
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  private_subnet_ids         = module.vpc.private_subnet_ids
  allowed_cidr_blocks        = var.allowed_ip_cidr_blocks
  ami_id                     = var.ami_id
  prometheus_instance_type   = var.prometheus_instance_type
  grafana_instance_type      = var.grafana_instance_type
  aws_region                 = var.region
  grafana_admin_password     = var.grafana_admin_password
  log_retention_days         = 30
  enable_deletion_protection = false
  alarm_actions              = [module.monitoring.sns_topic_arn]

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}