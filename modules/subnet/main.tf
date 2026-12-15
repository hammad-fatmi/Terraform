# PUBLIC subnets (ALB, bastion-style servers)
resource "aws_subnet" "tfpublicsubnet" {
  count                   = length(var.public_subnet_cidrs) # one per CIDR
  vpc_id                  = var.vpc_id
  cidr_block              = var.public_subnet_cidrs[count.index] # count.index = 0, 1
  availability_zone       = var.availability_zones[count.index]  # spread over AZs
  map_public_ip_on_launch = true                                 # auto public IP

  tags = {
    Name                     = "${var.project_name}-public-${count.index + 1}"
    "kubernetes.io/role/elb" = "1" # EKS can place public load balancers here
  }
}

# PRIVATE subnets (app servers, DB, EKS nodes)
resource "aws_subnet" "tfprivatesubnet" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = var.vpc_id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name                              = "${var.project_name}-private-${count.index + 1}"
    "kubernetes.io/role/internal-elb" = "1" # EKS internal load balancers
  }
}
