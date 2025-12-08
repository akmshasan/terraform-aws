output "cloudtrail_arn" {
  description = "ARN of the organization CloudTrail"
  value       = try(aws_cloudtrail.organization[0].arn, null)
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector"
  value       = try(aws_guardduty_detector.main[0].id, null)
}

output "config_recorder_name" {
  description = "Name of the AWS Config recorder"
  value       = try(aws_config_configuration_recorder.main[0].name, null)
}

output "security_hub_arn" {
  description = "ARN of Security Hub"
  value       = try(aws_securityhub_account.main[0].arn, null)
}
