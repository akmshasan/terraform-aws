variable "name_prefix" {
  description = "Prefix for the launch template name"
  type        = string
}

variable "image_id" {
  description = "AMI ID to use for instances"
  type        = string
}

variable "instance_type" {
  description = "Instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Key pair name"
  type        = string
  default     = null
}

variable "security_group_ids" {
  description = "List of security group IDs"
  type        = list(string)
  default     = []
}

variable "associate_public_ip_address" {
  description = "Associate public IP address"
  type        = bool
  default     = false
}

variable "user_data" {
  description = "User data script (will be base64 encoded if not already)"
  type        = string
  default     = ""
}

variable "user_data_base64" {
  description = "User data already base64 encoded (for Windows PowerShell scripts)"
  type        = string
  default     = null
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile name"
  type        = string
  default     = null
}

variable "enable_monitoring" {
  description = "Enable detailed monitoring"
  type        = bool
  default     = false
}

variable "ebs_optimized" {
  description = "Enable EBS optimization"
  type        = bool
  default     = false
}

variable "block_device_mappings" {
  description = "Block device mappings"
  type = list(object({
    device_name = string
    ebs = object({
      volume_size           = number
      volume_type           = optional(string, "gp3")
      delete_on_termination = optional(bool, true)
      encrypted             = optional(bool, true)
      iops                  = optional(number)
      throughput            = optional(number)
    })
  }))
  default = []
}

variable "metadata_options" {
  description = "Metadata options for the instance"
  type = object({
    http_endpoint               = optional(string, "enabled")
    http_tokens                 = optional(string, "required")
    http_put_response_hop_limit = optional(number, 1)
    instance_metadata_tags      = optional(string, "disabled")
  })
  default = {}
}

variable "tags" {
  description = "Tags to apply to instances launched from this template"
  type        = map(string)
  default     = {}
}

variable "template_tags" {
  description = "Tags to apply to the launch template itself"
  type        = map(string)
  default     = {}
}
