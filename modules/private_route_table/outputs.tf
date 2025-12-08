output "route_table_ids_by_az" {
  description = "Map of AZ => private route table ID"
  value       = { for az, rt in aws_route_table.this : az => rt.id }
}
