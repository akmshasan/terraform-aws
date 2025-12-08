# AWS VPC for dev
module "qa_vpc" {
  source = "../modules/vpc"

  name       = local.common_tags.Name
  env        = local.common_tags.Environment
  cidr_block = var.cidr_block
  tags       = local.common_tags
}

# IGW for qa VPC
module "qa_igw" {
  source = "../modules/igw"
  vpc_id = module.qa_vpc.vpc_id
  tags   = local.common_tags
}
