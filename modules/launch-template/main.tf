data "aws_ami" "tfamazonlinux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Launch template = recipe the ASG uses for every new server
resource "aws_launch_template" "tflaunchtemplate" {
  name_prefix            = "${var.project_name}-lt-" # AWS adds a unique suffix
  image_id               = data.aws_ami.tfamazonlinux.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [var.security_group_id]
  user_data              = base64encode(file("${path.module}/user-data.sh")) # startup script

  iam_instance_profile {
    name = var.instance_profile_name
  }

  tag_specifications {
    resource_type = "instance" # tag the servers it creates
    tags          = { Name = "${var.project_name}-asg-instance" }
  }
}
