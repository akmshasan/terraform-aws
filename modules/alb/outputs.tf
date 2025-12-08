output "alb_id" {
  description = "The ID of the load balancer"
  value       = aws_lb.this.id
}

output "alb_arn" {
  description = "The ARN of the load balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "The canonical hosted zone ID of the load balancer"
  value       = aws_lb.this.zone_id
}

output "target_group_arns" {
  description = "Map of target group ARNs"
  value = {
    for k, v in aws_lb_target_group.this : k => v.arn
  }
}

output "target_group_ids" {
  description = "Map of target group IDs"
  value = {
    for k, v in aws_lb_target_group.this : k => v.id
  }
}

output "listener_arns" {
  description = "Map of listener ARNs"
  value = {
    for k, v in aws_lb_listener.this : k => v.arn
  }
}

output "listener_ids" {
  description = "Map of listener IDs"
  value = {
    for k, v in aws_lb_listener.this : k => v.id
  }
}
