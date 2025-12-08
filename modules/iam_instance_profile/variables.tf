variable "role_name" {
  description = "Name of the IAM role"
  type        = string
}

variable "instance_profile_name" {
  description = "Name of the IAM instance profile (defaults to role_name-profile)"
  type        = string
  default     = null
}

variable "assume_role_policy" {
  description = "IAM assume role policy document (JSON)"
  type        = string
}

variable "inline_policies" {
  description = "Map of inline policy names to policy documents (JSON)"
  type        = map(string)
  default     = {}
}

variable "managed_policy_arns" {
  description = "Map of managed policy ARNs to attach"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to IAM resources"
  type        = map(string)
  default     = {}
}
