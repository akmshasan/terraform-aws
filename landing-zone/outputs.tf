output "organization_id" {
  description = "AWS Organization ID"
  value       = module.organization.organization_id
}

output "organization_arn" {
  description = "AWS Organization ARN"
  value       = module.organization.organization_arn
}

output "organizational_units" {
  description = "Map of OU names to their IDs"
  value       = module.organization.organizational_unit_ids
}

output "member_accounts" {
  description = "Map of member account names to their IDs"
  value       = local.account_ids
}

output "transit_gateway_id" {
  description = "Transit Gateway ID for VPC attachments"
  value       = try(module.transit_gateway[0].transit_gateway_id, null)
}

output "transit_gateway_arn" {
  description = "Transit Gateway ARN"
  value       = try(module.transit_gateway[0].transit_gateway_arn, null)
}

output "log_archive_bucket" {
  description = "S3 bucket for centralized logging"
  value       = try(module.centralized_logging[0].bucket_name, null)
}

output "log_archive_bucket_arn" {
  description = "ARN of log archive S3 bucket"
  value       = try(module.centralized_logging[0].bucket_arn, null)
}

output "cloudtrail_arn" {
  description = "Organization CloudTrail ARN"
  value       = try(module.security_services[0].cloudtrail_arn, null)
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = try(module.security_services[0].guardduty_detector_id, null)
}
