output "load_balancer_dns" {
  description = "DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}

output "load_balancer_arn" {
  description = "ARN of the load balancer"
  value       = aws_lb.main.arn
}

output "http_target_group_arn" {
  description = "ARN of the HTTP target group"
  value       = aws_lb_target_group.http.arn
}

output "sip_target_group_arn" {
  description = "ARN of the SIP target group"
  value       = aws_lb_target_group.sip.arn
}

output "target_group_arns" {
  description = "List of target group ARNs"
  value       = [aws_lb_target_group.http.arn, aws_lb_target_group.sip.arn]
}