terraform {
  backend "s3" {
    bucket  = "terraform-state-shafiul"
    key     = "landing-zone/terraform.tfstate"
    region  = "us-west-2"
    encrypt = true
  }
}
