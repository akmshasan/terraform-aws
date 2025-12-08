# Fetch available availability zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# List of availability zones
locals {
  # Sorted list of AZ names in the current region, e.g. us-west-2a..d
  azs = sort(data.aws_availability_zones.available.names)
}

# Common tags for all resources
locals {
  common_tags = {
    Owner       = "sre"
    Project     = "platform"
    Environment = "dev"
    Name        = "platform-dev"
  }
}

# VPC CIDR block from variable
locals {
  cidr_block = var.cidr_block
}

# Subnet configurations
locals {
  subnets = {
    k8s-workers = {
      cidrs = {
        us-west-2a = "10.0.0.0/22"
        us-west-2b = "10.0.4.0/22"
        us-west-2c = "10.0.8.0/22"
        us-west-2d = "10.0.12.0/22"
      }
      map_public_ip_on_launch = false
    },
    public = {
      cidrs = {
        us-west-2a = "10.0.20.0/22"
        us-west-2b = "10.0.24.0/22"
        us-west-2c = "10.0.28.0/22"
        us-west-2d = "10.0.32.0/22"
      }
      map_public_ip_on_launch = false
    },
    private = {
      cidrs = {
        us-west-2a = "10.0.40.0/22"
        us-west-2b = "10.0.44.0/22"
        us-west-2c = "10.0.48.0/22"
        us-west-2d = "10.0.52.0/22"
      }
      map_public_ip_on_launch = false
    },
    rds = {
      cidrs = {
        us-west-2a = "10.0.60.0/22"
        us-west-2b = "10.0.64.0/22"
        us-west-2c = "10.0.68.0/22"
        us-west-2d = "10.0.72.0/22"
      }
      map_public_ip_on_launch = false
    },
  }
}

# Convenience maps from subnet module outputs (maps keyed by AZ)
locals {
  public_subnets_by_az      = module.dev_subnets["public"].subnet_ids
  private_subnets_by_az     = module.dev_subnets["private"].subnet_ids
  rds_subnets_by_az         = module.dev_subnets["rds"].subnet_ids
  k8s_workers_subnets_by_az = module.dev_subnets["k8s-workers"].subnet_ids
}

# Convenience lists from subnet module outputs (for resources needing lists)
locals {
  public_subnet_ids      = values(module.dev_subnets["public"].subnet_ids)
  private_subnet_ids     = values(module.dev_subnets["private"].subnet_ids)
  rds_subnet_ids         = values(module.dev_subnets["rds"].subnet_ids)
  k8s_workers_subnet_ids = values(module.dev_subnets["k8s-workers"].subnet_ids)
}



