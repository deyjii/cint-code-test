# backend.tf
terraform {
  backend "s3" {
    bucket         = "cint-test-tf-state-bucket"
    key            = "cint-code-test/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}