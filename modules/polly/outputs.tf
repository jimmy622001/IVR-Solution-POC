output "polly_role_arn" {
  description = "ARN of the IAM role for Polly access"
  value       = aws_iam_role.polly_role.arn
}

output "tts_bucket_arn" {
  description = "ARN of the S3 bucket for TTS outputs"
  value       = var.create_tts_bucket ? aws_s3_bucket.tts_outputs[0].arn : var.tts_output_bucket_arn
}

output "tts_bucket_id" {
  description = "ID of the S3 bucket for TTS outputs"
  value       = var.create_tts_bucket ? aws_s3_bucket.tts_outputs[0].id : null
}