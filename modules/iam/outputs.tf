output "ec2_instance_profile_name" { value = aws_iam_instance_profile.tfec2profile.name }
output "eks_cluster_role_arn" { value = aws_iam_role.tfeksclusterrole.arn }
output "eks_node_role_arn" { value = aws_iam_role.tfeksnoderole.arn }
