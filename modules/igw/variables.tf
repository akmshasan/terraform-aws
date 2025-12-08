variable "vpc_id" {
  description = "VPC ID to attach the Internet Gateway to"
  type        = string
}

variable "tags" {
  description = "Common tags for the Internet Gateway"
  type        = map(string)
  default     = {}
}
