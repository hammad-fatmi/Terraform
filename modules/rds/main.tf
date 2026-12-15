# Tells RDS which subnets it may use (needs 2+ AZs)
resource "aws_db_subnet_group" "tfdbsubnetgroup" {
  name       = "${var.project_name}-db-subnets"
  subnet_ids = var.private_subnet_ids
}

# The database server
resource "aws_db_instance" "tfrds" {
  identifier             = "${var.project_name}-db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro" # smallest size
  allocated_storage      = 20            # GB
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.tfdbsubnetgroup.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false # private only
  skip_final_snapshot    = true  # lets destroy work
}
