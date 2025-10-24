output "connect_instance_id" {
  description = "ID of the Amazon Connect instance"
  value       = aws_connect_instance.ivr_instance.id
}

output "connect_instance_arn" {
  description = "ARN of the Amazon Connect instance"
  value       = aws_connect_instance.ivr_instance.arn
}

output "connect_phone_number" {
  description = "Provisioned phone number (if any)"
  value       = var.provision_phone_number ? aws_connect_phone_number.ivr_phone[0].phone_number : null
}