output "instance_ids" {
  description = "IDs of the EC2 instances"
  value       = aws_autoscaling_group.app.id
}

output "launch_template_id" {
  description = "ID of the launch template"
  value       = aws_launch_template.app.id
}

output "autoscaling_group_name" {
  description = "Name of the autoscaling group"
  value       = aws_autoscaling_group.app.name
}