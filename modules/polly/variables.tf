variable "create_tts_bucket" {
  description = "Whether to create an S3 bucket for TTS outputs"
  type        = bool
  default     = true
}

variable "tts_bucket_name" {
  description = "Name of the S3 bucket for TTS outputs"
  type        = string
  default     = "ivr-payment-tts-outputs"
}

variable "tts_output_bucket_arn" {
  description = "ARN of the S3 bucket for TTS outputs (if not creating one)"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}