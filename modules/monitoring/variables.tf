variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "instance_ids" {
  description = "IDs of the EC2 instances"
  type        = string
}

variable "db_instance_id" {
  description = "ID of the database instance"
  type        = string
}

variable "load_balancer_name" {
  description = "Name of the load balancer"
  type        = string
  default     = ""
}

variable "db_connection_threshold" {
  description = "Threshold for database connection alarm"
  type        = number
  default     = 80
}

variable "alert_emails" {
  description = "List of email addresses to send alerts to"
  type        = list(string)
  default     = []
}