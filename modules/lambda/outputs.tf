output "process_payment_lambda_arn" {
  description = "ARN of the payment processing Lambda function"
  value       = aws_lambda_function.process_payment.arn
}

output "verify_caller_lambda_arn" {
  description = "ARN of the caller verification Lambda function"
  value       = aws_lambda_function.verify_caller.arn
}

output "lambda_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.lambda_role.arn
}

output "payment_secrets_arn" {
  description = "ARN of the payment gateway secrets"
  value       = aws_secretsmanager_secret.payment_secrets.arn
}

output "db_secrets_arn" {
  description = "ARN of the database secrets"
  value       = aws_secretsmanager_secret.db_secrets.arn
}