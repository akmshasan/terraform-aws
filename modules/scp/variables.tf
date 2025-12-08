variable "policy_name" {
  description = "Name of the Service Control Policy"
  type        = string
}

variable "policy_description" {
  description = "Description of the Service Control Policy"
  type        = string
}

variable "policy_content" {
  description = "JSON policy document content"
  type        = string
}

variable "target_ids" {
  description = "Map of OU or account names to IDs to attach this policy to"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to the policy"
  type        = map(string)
  default     = {}
}
