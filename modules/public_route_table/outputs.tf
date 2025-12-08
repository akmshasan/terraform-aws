output "route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.this.id
}
output "route_table_arn" {
  description = "Public route table ARN"
  value       = aws_route_table.this.arn
}
