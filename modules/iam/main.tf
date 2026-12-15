# ---------- EC2 ----------
# Role = set of permissions; assume_role_policy says WHO can use it
resource "aws_iam_role" "tfec2role" {
  name = "${var.project_name}-ec2-role"
  assume_role_policy = jsonencode({ # HCL -> JSON
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" } # only EC2 service
    }]
  })
}

# AWS-managed policy: connect via SSM Session Manager (no SSH key needed)
resource "aws_iam_role_policy_attachment" "tfec2ssmattach" {
  role       = aws_iam_role.tfec2role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile = container that attaches the role to an EC2 instance
resource "aws_iam_instance_profile" "tfec2profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.tfec2role.name
}

# ---------- EKS cluster ----------
resource "aws_iam_role" "tfeksclusterrole" {
  name = "${var.project_name}-eks-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "eks.amazonaws.com" } # only EKS service
    }]
  })
}

resource "aws_iam_role_policy_attachment" "tfeksclusterattach" {
  role       = aws_iam_role.tfeksclusterrole.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# ---------- EKS worker nodes ----------
resource "aws_iam_role" "tfeksnoderole" {
  name = "${var.project_name}-eks-node-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" } # nodes are EC2 instances
    }]
  })
}

# for_each = one attachment per policy in the set
resource "aws_iam_role_policy_attachment" "tfeksnodeattach" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",          # join the cluster
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",               # pod networking
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly", # pull images from ECR
  ])
  role       = aws_iam_role.tfeksnoderole.name
  policy_arn = each.value # current item in the loop
}
