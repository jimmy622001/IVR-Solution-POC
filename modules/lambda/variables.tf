variable "lambda_zip_path" {
  description = "Path to the Lambda function zip file"
  type        = string
  default     = ""
}

variable "payment_gateway_url" {
  description = "URL of the payment gateway API"
  type        = string
  default     = "https://api.example-payment-gateway.com/v1"
}

variable "connect_instance_arn" {
  description = "ARN of the Amazon Connect instance"
  type        = string
}

variable "lex_bot_arn" {
  description = "ARN of the Amazon Lex bot"
  type        = string
}

variable "db_username" {
  description = "Username for database connection"
  type        = string
  default     = "ivr_app"
}

variable "db_host" {
  description = "Host for database connection"
  type        = string
}

variable "db_port" {
  description = "Port for database connection"
  type        = string
  default     = "3306"
}

variable "db_name" {
  description = "Database name for connection"
  type        = string
  default     = "ivr_payment_db"
}