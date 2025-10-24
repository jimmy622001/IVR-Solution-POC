output "bedrock_role_arn" {
  description = "ARN of the Bedrock IAM role"
  value       = aws_iam_role.bedrock_role.arn
}

output "bedrock_role_name" {
  description = "Name of the Bedrock IAM role"
  value       = aws_iam_role.bedrock_role.name
}

output "bedrock_log_group_name" {
  description = "Name of the Bedrock CloudWatch log group"
  value       = aws_cloudwatch_log_group.bedrock_logs.name
}