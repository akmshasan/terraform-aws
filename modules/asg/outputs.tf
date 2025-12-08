output "id" {
  description = "ID of the auto scaling group"
  value       = aws_autoscaling_group.this.id
}

output "arn" {
  description = "ARN of the auto scaling group"
  value       = aws_autoscaling_group.this.arn
}

output "name" {
  description = "Name of the auto scaling group"
  value       = aws_autoscaling_group.this.name
}

output "min_size" {
  description = "Minimum size of the auto scaling group"
  value       = aws_autoscaling_group.this.min_size
}

output "max_size" {
  description = "Maximum size of the auto scaling group"
  value       = aws_autoscaling_group.this.max_size
}

output "desired_capacity" {
  description = "Desired capacity of the auto scaling group"
  value       = aws_autoscaling_group.this.desired_capacity
}
