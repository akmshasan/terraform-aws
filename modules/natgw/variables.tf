variable "vpc_id" {
  type = string
}

variable "public_subnets_by_az" {
  description = "Map of AZ => public subnet ID (NAT lives here)"
  type        = map(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
