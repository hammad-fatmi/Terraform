#key pair
resource "aws_key_pair" "deployer" {
  key_name = "tws_terra_key"
  public_key = file("C:/Users/HP/Desktop/FatTerraform/terra-key.pub")
}

resource "aws_default_vpc" "default" {
  
}
# security Group 
resource "aws_security_group" "twsSecurity" {
  name = "allow ports"
  description =  "this sg is to open ports for ec2"
  vpc_id = aws_default_vpc.default.id #interpolation 
  
  # incoming
  ingress{
    description = "this is for ssh"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  #how many ip can access this port
    # in here any ip can access this port 22
  }
  # outgoing 
  egress  {
    description = "this is outgoing"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}

resource "aws_instance" "my-instance" {
  ami = var.ami_id  #amazon ec2's ami
  instance_type = "t2.micro"
  key_name = aws_key_pair.deployer.key_name
  security_groups = [aws_security_group.twsSecurity.name] 
  tags = {
    Name = "fatmi-terraAutomate"
  }
}