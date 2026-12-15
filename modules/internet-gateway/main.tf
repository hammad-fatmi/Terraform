# Internet Gateway: connects the VPC to the internet
resource "aws_internet_gateway" "tfigw" {
  vpc_id = var.vpc_id
  tags   = { Name = "${var.project_name}-igw" }
}
