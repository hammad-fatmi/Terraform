output "public_ips" { value = aws_instance.tfpublicec2[*].public_ip }
output "private_ips" { value = aws_instance.tfprivateec2[*].private_ip }
