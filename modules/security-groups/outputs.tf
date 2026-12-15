output "alb_sg_id" { value = aws_security_group.tfalbsg.id }
output "ec2_sg_id" { value = aws_security_group.tfec2sg.id }
output "rds_sg_id" { value = aws_security_group.tfrdssg.id }
