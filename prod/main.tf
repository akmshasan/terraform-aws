# AWS VPC for dev
module "prod_vpc" {
  source = "../modules/vpc"

  name       = local.common_tags.Name
  env        = local.common_tags.Environment
  cidr_block = var.cidr_block
  tags       = local.common_tags
}

# IGW for prod VPC
module "prod_igw" {
  source = "../modules/igw"
  vpc_id = module.prod_vpc.vpc_id
  tags   = local.common_tags
}
