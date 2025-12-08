variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "igw_id" {
  type        = string
  description = "IGW ID"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to the resources"
}
