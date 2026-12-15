# PUBLIC route table: internet traffic -> Internet Gateway
resource "aws_route_table" "tfpublicrt" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0" # everything outside the VPC
    gateway_id = var.igw_id
  }
  tags = { Name = "${var.project_name}-public-rt" }
}

# PRIVATE route table: internet traffic -> NAT Gateway
resource "aws_route_table" "tfprivatert" {
  vpc_id = var.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.nat_gateway_id
  }
  tags = { Name = "${var.project_name}-private-rt" }
}

# Association = "this subnet uses that route table"
resource "aws_route_table_association" "tfpublicrtassoc" {
  count          = length(var.public_subnet_ids)
  subnet_id      = var.public_subnet_ids[count.index]
  route_table_id = aws_route_table.tfpublicrt.id
}

resource "aws_route_table_association" "tfprivatertassoc" {
  count          = length(var.private_subnet_ids)
  subnet_id      = var.private_subnet_ids[count.index]
  route_table_id = aws_route_table.tfprivatert.id
}
