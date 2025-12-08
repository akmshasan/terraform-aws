variable "transit_gateway_name" {
  description = "Name of the Transit Gateway"
  type        = string
  default     = "organization-transit-gateway"
}

variable "amazon_side_asn" {
  description = "ASN for the Transit Gateway"
  type        = number
  default     = 64512
}

variable "organization_arn" {
  description = "ARN of the AWS Organization for RAM sharing"
  type        = string
}

variable "aws_region" {
  description = "AWS region for Transit Gateway"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
