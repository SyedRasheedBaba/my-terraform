terraform {
  backend "s3" {
    bucket       = "rasheed-terraform-515230700533-ap-southeast-2-an"
    key          = "ter-dec/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}