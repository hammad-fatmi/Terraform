# [*] = collect the id of every subnet into a list
output "public_subnet_ids" { value = aws_subnet.tfpublicsubnet[*].id }
output "private_subnet_ids" { value = aws_subnet.tfprivatesubnet[*].id }
