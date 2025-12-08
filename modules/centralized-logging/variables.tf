variable "bucket_name" {
  description = "Name of the S3 bucket for centralized logging"
  type        = string
}

variable "log_retention_days" {
  description = "Number of days to retain logs (0 for indefinite)"
  type        = number
  default     = 90
}

variable "enable_cloudtrail" {
  description = "Enable CloudTrail logging permissions"
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "Enable AWS Config logging permissions"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
