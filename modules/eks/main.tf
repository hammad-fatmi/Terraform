# EKS cluster = AWS-managed Kubernetes control plane
resource "aws_eks_cluster" "tfekscluster" {
  name     = "${var.project_name}-eks"
  role_arn = var.cluster_role_arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids = var.private_subnet_ids
  }
}

# Node group = EC2 workers that run your pods
resource "aws_eks_node_group" "tfeksnodegroup" {
  cluster_name    = aws_eks_cluster.tfekscluster.name
  node_group_name = "${var.project_name}-nodes"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.private_subnet_ids
  instance_types  = ["t3.small"]
  ami_type = "AL2023_x86_64_STANDARD"

  scaling_config {
    desired_size = 1
    min_size     = 1
    max_size     = 2
  }
}
