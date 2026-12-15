# VPC = your private network inside AWS
resource "aws_vpc" "tfvpc" {
  cidr_block           = var.vpc_cidr # IP range
  enable_dns_support   = true         # DNS resolution
  enable_dns_hostnames = true         # DNS names for instances

  tags = { Name = "${var.project_name}-vpc" }
}
