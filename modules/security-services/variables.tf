variable "log_bucket_name" {
  description = "Name of the S3 bucket for logs"
  type        = string
}

variable "enable_cloudtrail" {
  description = "Enable organization-wide CloudTrail"
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "Enable GuardDuty with organization configuration"
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "Enable AWS Config organization-wide"
  type        = bool
  default     = true
}

variable "enable_security_hub" {
  description = "Enable Security Hub"
  type        = bool
  default     = true
}

variable "security_account_id" {
  description = "Account ID to delegate security administration to"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
