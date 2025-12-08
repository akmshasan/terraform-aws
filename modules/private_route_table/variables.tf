variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "nat_gateways_by_az" {
  description = "Map of AZ => NAT GW ID"
  type        = map(string)
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {}
}

variable "tier" {
  description = "Tier label (private | rds | ...)"
  type        = string
}
