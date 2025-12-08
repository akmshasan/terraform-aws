terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

# Fetch landing zone outputs to get account IDs
data "terraform_remote_state" "landing_zone" {
  backend = "s3"

  config = {
    bucket = "terraform-state-shafiul"
    key    = "landing-zone/terraform.tfstate"
    region = "us-west-2"
  }
}

# Deploy resources in the management account (temporarily)
# TODO: Activate dev member account and uncomment assume_role below for multi-account isolation
provider "aws" {
  region = "us-west-2"

  # Uncomment after activating dev account (510144816849):
  # assume_role {
  #   role_arn = "arn:aws:iam::${data.terraform_remote_state.landing_zone.outputs.member_accounts["dev"]}:role/OrganizationAccountAccessRole"
  # }
}

provider "null" {

}

provider "random" {

}
