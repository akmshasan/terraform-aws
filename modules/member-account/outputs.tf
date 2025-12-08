output "account_id" {
  description = "AWS account ID"
  value       = aws_organizations_account.this.id
}

output "account_arn" {
  description = "AWS account ARN"
  value       = aws_organizations_account.this.arn
}

output "account_name" {
  description = "AWS account name"
  value       = aws_organizations_account.this.name
}

output "email" {
  description = "Account email address"
  value       = aws_organizations_account.this.email
}
