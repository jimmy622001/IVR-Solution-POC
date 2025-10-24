variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "days_to_glacier" {
  description = "Number of days before transitioning objects to Glacier"
  type        = number
  default     = 90
}

variable "days_to_expiration" {
  description = "Number of days before objects expire"
  type        = number
  default     = 365
}