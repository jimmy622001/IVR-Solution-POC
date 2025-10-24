output "grafana_url" {
  description = "URL to access Grafana dashboard"
  value       = "http://${aws_lb.grafana.dns_name}"
}

output "grafana_alb_dns" {
  description = "DNS name of Grafana Application Load Balancer"
  value       = aws_lb.grafana.dns_name
}

output "prometheus_security_group_id" {
  description = "Security group ID for Prometheus"
  value       = aws_security_group.prometheus.id
}

output "grafana_security_group_id" {
  description = "Security group ID for Grafana"
  value       = aws_security_group.grafana.id
}

output "prometheus_asg_name" {
  description = "Auto Scaling Group name for Prometheus"
  value       = aws_autoscaling_group.prometheus.name
}

output "grafana_asg_name" {
  description = "Auto Scaling Group name for Grafana"
  value       = aws_autoscaling_group.grafana.name
}