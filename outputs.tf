# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "db_subnet_ids" {
  description = "IDs of the database subnets"
  value       = module.vpc.db_subnet_ids
}

# Database Outputs
output "db_instance_id" {
  description = "ID of the RDS instance"
  value       = module.database.db_instance_id
}

output "db_endpoint" {
  description = "Endpoint of the RDS instance"
  value       = module.database.db_endpoint
}

# Compute Outputs
# Compute Outputs
output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = module.compute.instance_ids
}

# Load Balancer Outputs
output "load_balancer_arn" {
  description = "ARN of the load balancer"
  value       = module.loadbalancer.load_balancer_arn
}

output "load_balancer_dns" {
  description = "DNS name of the load balancer"
  value       = module.loadbalancer.load_balancer_dns
}

# Storage Outputs
output "recordings_bucket_name" {
  description = "Name of the recordings bucket"
  value       = module.storage.recordings_bucket_name
}

output "assets_bucket_name" {
  description = "Name of the assets bucket"
  value       = module.storage.assets_bucket_name
}

# Amazon Connect Outputs
output "connect_instance_id" {
  description = "ID of the Amazon Connect instance"
  value       = module.connect.connect_instance_id
}

output "connect_instance_arn" {
  description = "ARN of the Amazon Connect instance"
  value       = module.connect.connect_instance_arn
}

output "connect_phone_number" {
  description = "Provisioned phone number for the Connect instance"
  value       = module.connect.connect_phone_number
}

# Amazon Lex Outputs
output "bot_id" {
  description = "ID of the Lex bot"
  value       = module.lex.bot_id
}

# Lambda Outputs
output "process_payment_lambda_arn" {
  description = "ARN of the payment processing Lambda function"
  value       = module.lambda.process_payment_lambda_arn
}

output "verify_caller_lambda_arn" {
  description = "ARN of the caller verification Lambda function"
  value       = module.lambda.verify_caller_lambda_arn
}

# Payment Outputs
output "payment_security_group_id" {
  description = "ID of the payment security group"
  value       = module.payment.payment_security_group_id
}

output "payment_encryption_key_arn" {
  description = "ARN of the payment encryption key"
  value       = module.payment.payment_encryption_key_arn
}

# Bedrock Outputs
output "bedrock_role_arn" {
  description = "ARN of the Bedrock IAM role for Lex integration"
  value       = module.bedrock.bedrock_role_arn
}

output "bedrock_role_name" {
  description = "Name of the Bedrock IAM role"
  value       = module.bedrock.bedrock_role_name
}

# Observability Outputs
output "grafana_url" {
  description = "URL to access Grafana dashboard"
  value       = module.observability.grafana_url
}

output "grafana_alb_dns" {
  description = "DNS name of Grafana Application Load Balancer"
  value       = module.observability.grafana_alb_dns
}

output "prometheus_asg_name" {
  description = "Auto Scaling Group name for Prometheus"
  value       = module.observability.prometheus_asg_name
}

output "grafana_asg_name" {
  description = "Auto Scaling Group name for Grafana"
  value       = module.observability.grafana_asg_name
}
