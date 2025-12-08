variable "name" {
  description = "Name of the load balancer"
  type        = string
}

variable "internal" {
  description = "Whether the load balancer is internal"
  type        = bool
  default     = false
}

variable "subnets" {
  description = "List of subnet IDs for the load balancer"
  type        = list(string)
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "enable_cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing"
  type        = bool
  default     = true
}

variable "target_groups" {
  description = "Map of target groups to create"
  type = map(object({
    port                  = number
    protocol              = string
    health_check_enabled  = optional(bool, true)
    healthy_threshold     = optional(number, 2)
    unhealthy_threshold   = optional(number, 2)
    interval              = optional(number, 30)
    health_check_protocol = optional(string)
    deregistration_delay  = optional(number, 300)
  }))
}

variable "listeners" {
  description = "Map of listeners to create"
  type = map(object({
    port             = number
    protocol         = string
    target_group_key = string
  }))
}

variable "vpc_id" {
  description = "VPC ID for target groups"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
