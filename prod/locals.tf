data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # Sorted list of AZ names in the current region, e.g. us-west-2a..d
  azs = sort(data.aws_availability_zones.available.names)
}

locals {
  common_tags = {
    Owner       = "sre"
    Project     = "platform"
    Environment = "prod"
    Name        = "platform-prod"
  }
}
