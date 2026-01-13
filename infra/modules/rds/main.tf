# Group the Private Subnets for DB
resource "aws_db_subnet_group" "main" {
  name       = "${var.project}-db-subnet-group"
  subnet_ids = var.subnets
}

# Initialize RDS Instance
resource "aws_db_instance" "main" {
  identifier           = "${var.project}-db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro" 
  allocated_storage    = 20
  db_name              = var.db_name
  username             = var.user
  password             = var.pass
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.sg_id]
  skip_final_snapshot  = true 
  publicly_accessible  = false 
}