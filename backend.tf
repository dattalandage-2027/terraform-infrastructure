terraform {
  backend "s3" {
    # Values are supplied from backend.hcl during `terraform init`.
    bucket         = ""
    key            = "terraform-infrastructure/ec2/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = ""
  }
}
