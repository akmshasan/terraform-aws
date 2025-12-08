# AWS VPC for dev
module "dev_vpc" {
  source = "../modules/vpc"

  name       = local.common_tags.Name
  env        = local.common_tags.Environment
  cidr_block = local.cidr_block
  tags       = local.common_tags
}

# IGW for dev VPC
module "dev_igw" {
  source = "../modules/igw"
  vpc_id = module.dev_vpc.vpc_id
  tags   = local.common_tags
}

# Subnets for dev VPC
module "dev_subnets" {
  source = "../modules/subnets"

  for_each = local.subnets

  vpc_id                  = module.dev_vpc.vpc_id
  cidrs                   = each.value.cidrs
  tier                    = "dev-${each.key}" # dev-public, dev-private, dev-rds
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
  tags                    = local.common_tags
}

# NAT Gateways for dev VPC
module "dev_natgw" {
  source = "../modules/natgw"

  vpc_id               = module.dev_vpc.vpc_id
  public_subnets_by_az = local.public_subnets_by_az
  tags                 = local.common_tags
}


# Public Route Table for dev VPC
module "dev_public_rt" {
  source = "../modules/public_route_table"

  vpc_id = module.dev_vpc.vpc_id
  igw_id = module.dev_igw.igw_id
  tags   = local.common_tags
}

# Associate public subnets with public route table for dev VPC
module "dev_public_rt_assoc" {
  source = "../modules/rt_association"

  route_table_id = module.dev_public_rt.route_table_id
  subnet_ids     = local.public_subnets_by_az
}

# Private Route Table for dev VPC
module "dev_private_rt" {
  source = "../modules/private_route_table"

  vpc_id             = module.dev_vpc.vpc_id
  nat_gateways_by_az = module.dev_natgw.nat_gateway_ids_by_az
  tags               = local.common_tags
  tier               = "private"
}

# RDS Route Table for dev VPC
module "dev_rds_rt" {
  source = "../modules/private_route_table"

  vpc_id             = module.dev_vpc.vpc_id
  nat_gateways_by_az = module.dev_natgw.nat_gateway_ids_by_az
  tags               = local.common_tags
  tier               = "rds"
}

# Associate private subnets with private route table for dev VPC
module "dev_private_rt_assoc" {
  source = "../modules/rt_association_az"

  route_table_ids_by_az = module.dev_private_rt.route_table_ids_by_az
  subnet_ids_by_az      = local.private_subnets_by_az
}

# RDS Route Table for dev VPC
module "dev_rds_rt_assoc" {
  source = "../modules/rt_association_az"

  route_table_ids_by_az = module.dev_rds_rt.route_table_ids_by_az
  subnet_ids_by_az      = local.rds_subnets_by_az
}

# K8s Workers Route Table for dev VPC
module "dev_k8s_workers_rt" {
  source = "../modules/private_route_table"

  vpc_id             = module.dev_vpc.vpc_id
  nat_gateways_by_az = module.dev_natgw.nat_gateway_ids_by_az
  tags               = local.common_tags
  tier               = "k8s-workers"
}

# Associate k8s-workers subnets with k8s-workers route table for dev VPC
module "dev_k8s_workers_rt_assoc" {
  source = "../modules/rt_association_az"

  route_table_ids_by_az = module.dev_k8s_workers_rt.route_table_ids_by_az
  subnet_ids_by_az      = local.k8s_workers_subnets_by_az
}
