variable "account_name" {
  description = "Name of the AWS account"
  type        = string
}

variable "email" {
  description = "Email address for the account"
  type        = string
}

variable "organizational_unit_id" {
  description = "ID of the organizational unit to place the account in"
  type        = string
}

variable "role_name" {
  description = "Name of the IAM role for organization access"
  type        = string
  default     = "OrganizationAccountAccessRole"
}

variable "close_on_deletion" {
  description = "Whether to close the account on deletion"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to the account"
  type        = map(string)
  default     = {}
}
