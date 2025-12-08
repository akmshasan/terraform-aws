variable "route_table_id" {
  type = string
}

variable "subnet_ids" {
  description = "Map or list of subnet IDs to associate"
  type        = map(string)
}
