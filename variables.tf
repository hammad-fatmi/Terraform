# Inputs for the whole project (values live in terraform.tfvars)
variable "region" { type = string }       # e.g. us-east-1
variable "project_name" { type = string } # prefix for resource names
variable "environment" { type = string }  # dev / stage / prod
variable "vpc_cidr" { type = string }     # IP range of the network
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }
variable "instance_type" { type = string } # EC2 size
variable "my_ip_cidr" { type = string }    # your IP, e.g. "1.2.3.4/32"

variable "db_name" { type = string }
variable "db_username" { type = string }
variable "db_password" {
  type      = string
  sensitive = true # hidden in plan/apply output
}
