variable "organization_feature_set" {
  description = "Feature set for AWS Organizations (ALL or CONSOLIDATED_BILLING)"
  type        = string
  default     = "ALL"
}

variable "aws_service_access_principals" {
  description = "List of AWS service principals to enable for organization access"
  type        = list(string)
  default = [
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "guardduty.amazonaws.com",
    "securityhub.amazonaws.com",
    "sso.amazonaws.com",
    "ram.amazonaws.com",
  ]
}

variable "enabled_policy_types" {
  description = "List of policy types to enable for the organization"
  type        = list(string)
  default = [
    "SERVICE_CONTROL_POLICY",
    "TAG_POLICY",
    "BACKUP_POLICY",
  ]
}

variable "organizational_units" {
  description = "List of organizational unit names to create"
  type        = list(string)
  default = [
    "Security",
    "Infrastructure",
    "Workloads",
    "Suspended",
  ]
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
