variable "name" {
  description = "Name prefix for VPC and subnets"
  type        = string
}

variable "env" {
  description = "Environment name (dev|qa|prod)"
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR block"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}
