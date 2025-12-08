variable "route_table_ids_by_az" {
  description = "Map of AZ => route table ID"
  type        = map(string)
}

variable "subnet_ids_by_az" {
  description = "Map of AZ => subnet ID"
  type        = map(string)
}
