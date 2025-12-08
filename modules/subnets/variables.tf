variable "vpc_id" {
  type        = string
  description = "VPC ID to create subnets in"
}

variable "cidrs" {
  type        = map(string) # az -> cidr
  description = "Subnet CIDRs per AZ"
}

variable "tier" {
  type        = string
  description = "Tier label (workers|public|private|rds|...)"
}

variable "map_public_ip_on_launch" {
  type        = bool
  description = "Whether to assign public IPs on launch"
}

variable "tags" {
  type        = map(string)
  description = "Common tags"
  default     = {}
}
