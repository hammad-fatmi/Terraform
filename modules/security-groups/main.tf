# ALB firewall: internet can reach the load balancer
resource "aws_security_group" "tfalbsg" {
  name   = "${var.project_name}-alb-sg"
  vpc_id = var.vpc_id

  ingress { # traffic coming IN
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress { # traffic going OUT (all allowed)
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 firewall: web only from ALB, SSH only from your IP
resource "aws_security_group" "tfec2sg" {
  name   = "${var.project_name}-ec2-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.tfalbsg.id] # source = ALB's SG
  }
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr] # only YOUR IP
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# RDS firewall: only EC2 can reach the database
resource "aws_security_group" "tfrdssg" {
  name   = "${var.project_name}-rds-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 3306 # MySQL
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.tfec2sg.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
