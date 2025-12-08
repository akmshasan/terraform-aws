terraform {
  backend "s3" {
    bucket  = "terraform-state-shafiul"
    key     = "env/dev/terraform.tfstate"
    region  = "us-west-2"
    encrypt = true
  }
}
