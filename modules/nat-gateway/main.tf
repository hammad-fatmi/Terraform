# Elastic IP: fixed public IP for the NAT
resource "aws_eip" "tfnateip" {
  domain = "vpc"
  tags   = { Name = "${var.project_name}-nat-eip" }
}

# NAT Gateway: private servers reach the internet through it (outbound only)
resource "aws_nat_gateway" "tfnat" {
  allocation_id = aws_eip.tfnateip.id  # attach the Elastic IP
  subnet_id     = var.public_subnet_id # must be a PUBLIC subnet
  tags          = { Name = "${var.project_name}-nat" }
}
