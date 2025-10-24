variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "allowed_ip_cidr_blocks" {
  description = "CIDR blocks allowed to access the public resources"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "db_maintenance_cidr_blocks" {
  description = "CIDR blocks allowed for database maintenance"
  type        = list(string)
  default     = ["10.0.0.0/24"] # Should be restricted to specific IPs
}