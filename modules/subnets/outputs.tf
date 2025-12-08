output "subnet_ids" {
  description = "Subnet IDs keyed by AZ"
  value       = { for az, s in aws_subnet.this : az => s.id }
}
