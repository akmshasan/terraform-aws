output "organization_id" {
  description = "AWS Organization ID"
  value       = aws_organizations_organization.main[0].id
}

output "organization_arn" {
  description = "AWS Organization ARN"
  value       = aws_organizations_organization.main[0].arn
}

output "root_account_id" {
  description = "Root/Management account ID"
  value       = local.root_account_id
}

output "organizational_unit_ids" {
  description = "Map of OU names to their IDs"
  value       = local.ou_ids
}

output "organizational_units" {
  description = "All organizational unit resources"
  value       = aws_organizations_organizational_unit.ous
}
