output "nat_gateway_ids_by_az" {
  description = "Map of AZ => NAT gateway ID"
  value       = { for az, nat in aws_nat_gateway.this : az => nat.id }
}
