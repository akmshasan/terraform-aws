output "transit_gateway_id" {
  description = "ID of the Transit Gateway"
  value       = aws_ec2_transit_gateway.main.id
}

output "transit_gateway_arn" {
  description = "ARN of the Transit Gateway"
  value       = aws_ec2_transit_gateway.main.arn
}

output "transit_gateway_owner_id" {
  description = "Owner ID of the Transit Gateway"
  value       = aws_ec2_transit_gateway.main.owner_id
}

output "route53_zone_id" {
  description = "ID of the internal Route 53 zone"
  value       = aws_route53_zone.internal.zone_id
}

output "route53_zone_arn" {
  description = "ARN of the internal Route 53 zone"
  value       = aws_route53_zone.internal.arn
}
