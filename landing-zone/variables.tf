variable "aws_region" {
  description = "AWS region for landing zone resources"
  type        = string
  default     = "us-west-2"
}

variable "organization_feature_set" {
  description = "Feature set for AWS Organizations (ALL or CONSOLIDATED_BILLING)"
  type        = string
  default     = "ALL"
}

variable "enable_cloudtrail" {
  description = "Enable organization-wide CloudTrail (minimal cost ~$2-5/month)"
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "Enable GuardDuty with delegated admin (cost ~$4-15/month, 30-day free trial)"
  type        = bool
  default     = false
}

variable "enable_config" {
  description = "Enable AWS Config organization-wide (cost ~$2-10/month)"
  type        = bool
  default     = false
}

variable "enable_security_hub" {
  description = "Enable Security Hub with delegated admin (cost ~$1-3/month)"
  type        = bool
  default     = false
}

variable "enable_transit_gateway" {
  description = "Enable Transit Gateway for multi-account connectivity (cost ~$36/month even if unused)"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Number of days to retain logs in S3"
  type        = number
  default     = 90
}

variable "member_accounts" {
  description = "Member accounts to create"
  type = map(object({
    email               = string
    organizational_unit = string
  }))
  default = {
    dev = {
      email               = "akmshasan+aws-dev@yahoo.com"
      organizational_unit = "Workloads"
    }
    qa = {
      email               = "akmshasan+aws-qa@yahoo.com"
      organizational_unit = "Workloads"
    }
    prod = {
      email               = "akmshasan+aws-prod@yahoo.com"
      organizational_unit = "Workloads"
    }
    security = {
      email               = "akmshasan+aws-security@yahoo.com"
      organizational_unit = "Security"
    }
    logging = {
      email               = "akmshasan+aws-logging@yahoo.com"
      organizational_unit = "Security"
    }
    network = {
      email               = "akmshasan+aws-network@yahoo.com"
      organizational_unit = "Infrastructure"
    }
  }
}

variable "allowed_regions" {
  description = "AWS regions allowed for resource creation (enforced via SCP)"
  type        = list(string)
  default     = ["us-west-2", "us-east-1"]
}

variable "transit_gateway_asn" {
  description = "ASN for Transit Gateway"
  type        = number
  default     = 64512
}

variable "tags" {
  description = "Common tags for all landing zone resources"
  type        = map(string)
  default = {
    ManagedBy   = "Terraform"
    Environment = "Landing-Zone"
    Project     = "AWS-Landing-Zone"
  }
}
