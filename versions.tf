# Pin Terraform + provider versions
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws" # where to download the AWS plugin
      version = "~> 5.0"        # any 5.x version
    }
  }
}
