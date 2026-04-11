data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "tls_private_key" "ec2_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "ec2_private_key" {
  content         = tls_private_key.ec2_key.private_key_pem
  filename        = "${path.module}/${var.private_key_filename}"
  file_permission = "0600"
}

resource "aws_key_pair" "ec2_key" {
  key_name   = var.generated_key_name
  public_key = tls_private_key.ec2_key.public_key_openssh

  tags = {
    Name = var.generated_key_name
  }
}

resource "aws_vpc" "epicbook" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "epicbook-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.epicbook.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "epicbook-public-subnet"
  }
}

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.epicbook.id
  cidr_block        = var.private_subnet_a_cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "epicbook-private-subnet-a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.epicbook.id
  cidr_block        = var.private_subnet_b_cidr
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "epicbook-private-subnet-b"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.epicbook.id

  tags = {
    Name = "epicbook-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.epicbook.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "epicbook-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "ec2" {
  name        = "epicbook-ec2-sg"
  description = "Allow SSH and HTTP to the EpicBook EC2 instance"
  vpc_id      = aws_vpc.epicbook.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidr_blocks
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.http_allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "epicbook-ec2-sg"
  }
}

resource "aws_security_group" "rds" {
  name        = "epicbook-rds-sg"
  description = "Allow MySQL access only from the EpicBook EC2 security group"
  vpc_id      = aws_vpc.epicbook.id

  ingress {
    description     = "MySQL from EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "epicbook-rds-sg"
  }
}

resource "aws_instance" "epicbook" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.ec2_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  key_name                    = aws_key_pair.ec2_key.key_name
  associate_public_ip_address = false
  user_data                   = templatefile("${path.module}/user_data.sh.tpl", { app_repo_url = var.app_repo_url })

  credit_specification {
    cpu_credits = "standard"
  }
  tags = {
    Name = "epicbook-ec2"
  }
}

resource "aws_eip" "ec2" {
  domain = "vpc"

  tags = {
    Name = "epicbook-ec2-eip"
  }
}

resource "aws_eip_association" "ec2" {
  instance_id   = aws_instance.epicbook.id
  allocation_id = aws_eip.ec2.id
}

resource "aws_db_subnet_group" "epicbook" {
  name       = "epicbook-db-subnet-group"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

  tags = {
    Name = "epicbook-db-subnet-group"
  }
}

resource "aws_db_instance" "epicbook" {
  identifier              = "epicbook-mysql"
  allocated_storage       = 20
  engine                  = "mysql"
  instance_class          = var.db_instance_class
  db_name                 = var.db_name
  username                = var.db_username
  password                = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.epicbook.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = false
  skip_final_snapshot     = true
  deletion_protection     = false
  backup_retention_period = 0
  apply_immediately       = true

  tags = {
    Name = "epicbook-mysql"
  }
}