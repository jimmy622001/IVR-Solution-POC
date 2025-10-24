variable "region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "ivr-payment-poc"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# VPC Variables
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets_cidr" {
  description = "CIDR blocks for the public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnets_cidr" {
  description = "CIDR blocks for the private subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "db_subnets_cidr" {
  description = "CIDR blocks for the database subnets"
  type        = list(string)
  default     = ["10.0.5.0/24", "10.0.6.0/24"]
}

variable "availability_zones" {
  description = "Availability zones for the subnets"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

# Security Variables
variable "allowed_ip_cidr_blocks" {
  description = "CIDR blocks allowed to access the public resources"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Should be restricted in production
}

# Database Variables
variable "db_instance_class" {
  description = "Instance class for the RDS database"
  type        = string
  default     = "db.t3.medium"
}

variable "db_name" {
  description = "Name of the database"
  type        = string
  default     = "ivrpaymentdb"
}

variable "db_username" {
  description = "Username for the database"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "db_password" {
  description = "Password for the database"
  type        = string
  sensitive   = true
}

# Compute Variables
variable "instance_type" {
  description = "Instance type for the EC2 instances"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "Name of the key pair for SSH access"
  type        = string
  default     = "ivr-payment-key"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instances"
  type        = string
  default     = "ami-0c55b159cbfafe1f0" # Update with appropriate AMI
}

# Auto Scaling Variables
variable "min_capacity" {
  description = "Minimum number of EC2 instances"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of EC2 instances"
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Desired number of EC2 instances"
  type        = number
  default     = 2
}

# Backup Variables
variable "backup_retention_period" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
}

# Amazon Connect Variables
variable "time_zone" {
  description = "Default time zone for Connect instance"
  type        = string
  default     = "Europe/London"
}

variable "contact_flow_content" {
  description = "JSON content for the main contact flow"
  type        = string
  default     = "{\"Version\": \"2019-10-30\", \"StartAction\": \"12345678-1234-1234-1234-123456789012\", \"Metadata\": {\"entryPointPosition\": {\"x\": 20, \"y\": 20}}, \"Actions\": []}" # Placeholder
}

variable "provision_phone_number" {
  description = "Whether to provision a phone number for Connect"
  type        = bool
  default     = false
}

variable "phone_country_code" {
  description = "Country code for the phone number"
  type        = string
  default     = "GB"
}

# Amazon Lex Variables
variable "bot_locale" {
  description = "The locale for the Lex bot"
  type        = string
  default     = "en_US"
}

# Lambda Variables
variable "lambda_zip_path" {
  description = "Path to the Lambda function zip file"
  type        = string
  default     = "" # Empty means using dummy code
}

variable "payment_gateway_url" {
  description = "URL for the payment gateway integration"
  type        = string
  default     = "https://api.example-payment-gateway.com/v1"
}

# Certificate ARN for HTTPS
variable "certificate_arn" {
  description = "ARN of the SSL certificate for HTTPS"
  type        = string
  default     = "" # Empty means no certificate
}
# ... keep all existing variables ...

# Add these new variables at the end of the file

# Observability Configuration
variable "prometheus_instance_type" {
  description = "Instance type for Prometheus server"
  type        = string
  default     = "t3.medium"
}

variable "grafana_instance_type" {
  description = "Instance type for Grafana server"
  type        = string
  default     = "t3.small"
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana dashboard"
  type        = string
  sensitive   = true
}