# S3 Terraform state file backend
terraform {
  backend "s3" {
    bucket = "sa2101-terraform-state"
    key = "foundation/terraform.tfstate"
    region = "eu-north-1"
  }
}