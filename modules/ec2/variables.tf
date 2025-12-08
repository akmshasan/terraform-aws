variable "instances" {
  description = "Map of EC2 instances to create"
  type = map(object({
    ami           = string
    instance_type = string
    subnet_id     = string
    key_name      = optional(string)
    user_data     = optional(string)

    vpc_security_group_ids = optional(list(string), [])

    associate_public_ip_address = optional(bool, false)

    root_block_device = optional(object({
      volume_size           = optional(number, 8)
      volume_type           = optional(string, "gp3")
      delete_on_termination = optional(bool, true)
      encrypted             = optional(bool, true)
    }), {})

    ebs_block_device = optional(list(object({
      device_name           = string
      volume_size           = number
      volume_type           = optional(string, "gp3")
      delete_on_termination = optional(bool, true)
      encrypted             = optional(bool, true)
    })), [])

    monitoring              = optional(bool, false)
    disable_api_termination = optional(bool, false)

    tags = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags to apply to all instances"
  type        = map(string)
  default     = {}
}
