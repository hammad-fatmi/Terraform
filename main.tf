# Reads the list of AZs in the region (creates nothing)
data "aws_availability_zones" "tfazs" {
  state = "available"
}

# 1) VPC: our private network
module "tfvpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
}

# 2) Subnets: public + private slices of the VPC
module "tfsubnet" {
  source               = "./modules/subnet"
  project_name         = var.project_name
  vpc_id               = module.tfvpc.vpc_id # output of one module -> input of the next
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = data.aws_availability_zones.tfazs.names
}

# 3) Internet Gateway: door to the internet
module "tfigw" {
  source       = "./modules/internet-gateway"
  project_name = var.project_name
  vpc_id       = module.tfvpc.vpc_id
}

# 4) NAT Gateway: private subnets go OUT to the internet
module "tfnat" {
  source           = "./modules/nat-gateway"
  project_name     = var.project_name
  public_subnet_id = module.tfsubnet.public_subnet_ids[0] # NAT lives in a PUBLIC subnet
  depends_on       = [module.tfigw]                       # IGW first
}

# 5) Route tables: traffic road signs
module "tfroutetables" {
  source             = "./modules/route-tables"
  project_name       = var.project_name
  vpc_id             = module.tfvpc.vpc_id
  igw_id             = module.tfigw.igw_id
  nat_gateway_id     = module.tfnat.nat_gateway_id
  public_subnet_ids  = module.tfsubnet.public_subnet_ids
  private_subnet_ids = module.tfsubnet.private_subnet_ids
}

# 6) Security groups: firewalls
module "tfsecuritygroups" {
  source       = "./modules/security-groups"
  project_name = var.project_name
  vpc_id       = module.tfvpc.vpc_id
  my_ip_cidr   = var.my_ip_cidr
}

# 7) IAM: permissions
module "tfiam" {
  source       = "./modules/iam"
  project_name = var.project_name
}

# 8) ALB: public load balancer
module "tfalb" {
  source            = "./modules/alb"
  project_name      = var.project_name
  vpc_id            = module.tfvpc.vpc_id
  public_subnet_ids = module.tfsubnet.public_subnet_ids
  alb_sg_id         = module.tfsecuritygroups.alb_sg_id
}

# 9) Launch template: recipe for ASG servers
module "tflaunchtemplate" {
  source                = "./modules/launch-template"
  project_name          = var.project_name
  instance_type         = var.instance_type
  security_group_id     = module.tfsecuritygroups.ec2_sg_id
  instance_profile_name = module.tfiam.ec2_instance_profile_name
}

# 10) Auto Scaling Group
module "tfautoscaling" {
  source             = "./modules/autoscaling"
  project_name       = var.project_name
  private_subnet_ids = module.tfsubnet.private_subnet_ids
  launch_template_id = module.tflaunchtemplate.launch_template_id
  target_group_arn   = module.tfalb.target_group_arn
  depends_on         = [module.tfroutetables] # NAT route must exist before servers boot
}

# 11) Standalone EC2 instances
module "tfec2" {
  source                = "./modules/ec2"
  project_name          = var.project_name
  instance_type         = var.instance_type
  public_subnet_ids     = module.tfsubnet.public_subnet_ids
  private_subnet_ids    = module.tfsubnet.private_subnet_ids
  ec2_sg_id             = module.tfsecuritygroups.ec2_sg_id
  instance_profile_name = module.tfiam.ec2_instance_profile_name
}

# 12) ECR: Docker image storage
module "tfecr" {
  source       = "./modules/ecr"
  project_name = var.project_name
}

# 13) EKS: Kubernetes cluster + nodes
module "tfeks" {
  source             = "./modules/eks"
  project_name       = var.project_name
  private_subnet_ids = module.tfsubnet.private_subnet_ids
  cluster_role_arn   = module.tfiam.eks_cluster_role_arn
  node_role_arn      = module.tfiam.eks_node_role_arn
  depends_on         = [module.tfiam, module.tfroutetables]
}

# 14) RDS: MySQL database in private subnets
module "tfrds" {
  source             = "./modules/rds"
  project_name       = var.project_name
  private_subnet_ids = module.tfsubnet.private_subnet_ids
  rds_sg_id          = module.tfsecuritygroups.rds_sg_id
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
}
