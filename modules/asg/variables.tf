variable "name_prefix" {
  description = "Prefix for the auto scaling group name"
  type        = string
}

variable "min_size" {
  description = "Minimum number of instances"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances"
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Desired number of instances"
  type        = number
  default     = 2
}

variable "vpc_zone_identifier" {
  description = "List of subnet IDs to launch instances in"
  type        = list(string)
}

variable "launch_template_id" {
  description = "ID of the launch template"
  type        = string
}

variable "launch_template_version" {
  description = "Launch template version to use"
  type        = string
  default     = "$Latest"
}

variable "target_group_arns" {
  description = "List of target group ARNs"
  type        = list(string)
  default     = []
}

variable "health_check_type" {
  description = "Health check type (EC2 or ELB)"
  type        = string
  default     = "EC2"
}

variable "health_check_grace_period" {
  description = "Time after instance comes into service before checking health"
  type        = number
  default     = 300
}

variable "default_cooldown" {
  description = "Amount of time, in seconds, after a scaling activity completes before another can start"
  type        = number
  default     = 300
}

variable "termination_policies" {
  description = "List of policies to decide how instances are terminated"
  type        = list(string)
  default     = ["Default"]
}

variable "enabled_metrics" {
  description = "List of metrics to collect"
  type        = list(string)
  default     = []
}

variable "wait_for_capacity_timeout" {
  description = "Maximum time to wait for desired capacity"
  type        = string
  default     = "10m"
}

variable "protect_from_scale_in" {
  description = "Protect instances from scale in"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Map of tags to apply to instances"
  type        = map(string)
  default     = {}
}
