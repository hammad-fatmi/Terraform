# Newest Amazon Linux 2023 image (AMI IDs differ per region, so look it up)
data "aws_ami" "tfamazonlinux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Newest Ubuntu 24.04 image
data "aws_ami" "tfubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# 2 Amazon Linux servers in PUBLIC subnets
resource "aws_instance" "tfpublicec2" {
  count                  = 2 # tfpublicec2[0], tfpublicec2[1]
  ami                    = data.aws_ami.tfamazonlinux.id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_ids[count.index]
  vpc_security_group_ids = [var.ec2_sg_id]
  iam_instance_profile   = var.instance_profile_name

  tags = { Name = "${var.project_name}-public-${count.index + 1}" }
}

# 2 Ubuntu servers in PRIVATE subnets
resource "aws_instance" "tfprivateec2" {
  count                  = 2
  ami                    = data.aws_ami.tfubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_ids[count.index]
  vpc_security_group_ids = [var.ec2_sg_id]
  iam_instance_profile   = var.instance_profile_name

  tags = { Name = "${var.project_name}-private-${count.index + 1}" }
}
