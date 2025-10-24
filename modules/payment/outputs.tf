output "payment_security_group_id" {
  description = "ID of the payment security group"
  value       = aws_security_group.payment_sg.id
}

output "payment_encryption_key_arn" {
  description = "ARN of the payment encryption key"
  value       = aws_kms_key.payment_encryption_key.arn
}

output "payment_logs_bucket_arn" {
  description = "ARN of the payment logs bucket"
  value       = aws_s3_bucket.payment_logs.arn
}