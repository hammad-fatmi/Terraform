# Printed after `terraform apply`
output "vpc_id" { value = module.tfvpc.vpc_id }
output "public_subnet_ids" { value = module.tfsubnet.public_subnet_ids }
output "private_subnet_ids" { value = module.tfsubnet.private_subnet_ids }
output "ec2_public_ips" { value = module.tfec2.public_ips }
output "alb_dns_name" { value = module.tfalb.alb_dns_name }
output "ecr_repository_url" { value = module.tfecr.repository_url }
output "eks_cluster_name" { value = module.tfeks.cluster_name }
output "rds_endpoint" { value = module.tfrds.endpoint }
