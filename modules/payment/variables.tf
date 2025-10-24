variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "allowed_security_group_ids" {
  description = "List of security group IDs that can access payment services"
  type        = list(string)
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "environment" {
  description = "Environment (dev, test, prod)"
  type        = string
  default     = "dev"
}

variable "lambda_role_arn" {
  description = "ARN of the Lambda execution role that needs to access payment encryption keys"
  type        = string
}