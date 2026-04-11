terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  description = "AWS region for the resources."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "generated_key_name" {
  description = "Name for the Terraform-generated AWS key pair."
  type        = string
  default     = "react-app-generated-key"
}

variable "private_key_filename" {
  description = "Local filename for the generated PEM private key."
  type        = string
  default     = "react-app-generated-key.pem"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/20.04/stable/current/amd64/hvm/ebs-gp2/ami-id"
}

resource "tls_private_key" "react_vm_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "react_vm_private_key" {
  content         = tls_private_key.react_vm_key.private_key_pem
  filename        = "${path.module}/${var.private_key_filename}"
  file_permission = "0600"
}

resource "aws_key_pair" "react_vm_key" {
  key_name   = var.generated_key_name
  public_key = tls_private_key.react_vm_key.public_key_openssh

  tags = {
    Name = var.generated_key_name
  }
}

resource "aws_vpc" "react_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "react-app-vpc"
  }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.react_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "react-app-public-subnet"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.react_vpc.id

  tags = {
    Name = "react-app-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.react_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "react-app-public-rt"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "react_sg" {
  name        = "react-app-sg"
  description = "Allow SSH and HTTP"
  vpc_id      = aws_vpc.react_vpc.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "react-app-sg"
  }
}

resource "aws_network_interface" "react_nic" {
  subnet_id       = aws_subnet.public_subnet.id
  security_groups = [aws_security_group.react_sg.id]

  tags = {
    Name = "react-app-nic"
  }
}

resource "aws_eip" "react_public_ip" {
  domain = "vpc"

  tags = {
    Name = "react-app-eip"
  }
}

resource "aws_eip_association" "react_eip_assoc" {
  allocation_id        = aws_eip.react_public_ip.id
  network_interface_id = aws_network_interface.react_nic.id
}

resource "aws_instance" "react_vm" {
  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = var.instance_type
  key_name      = aws_key_pair.react_vm_key.key_name

  network_interface {
    network_interface_id = aws_network_interface.react_nic.id
    device_index         = 0
  }

  tags = {
    Name = "react-app-vm"
  }
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.react_vm.id
}

output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_eip.react_public_ip.public_ip
}

output "public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.react_vm.public_dns
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.react_vpc.id
}

output "subnet_id" {
  description = "Public subnet ID"
  value       = aws_subnet.public_subnet.id
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.react_sg.id
}

output "key_pair_name" {
  description = "Generated AWS key pair name"
  value       = aws_key_pair.react_vm_key.key_name
}

output "public_key_openssh" {
  description = "Generated public key in OpenSSH format"
  value       = tls_private_key.react_vm_key.public_key_openssh
}

output "private_key_pem" {
  description = "Generated private key in PEM format"
  value       = tls_private_key.react_vm_key.private_key_pem
  sensitive   = true
}

output "private_key_path" {
  description = "Local path where Terraform saves the generated PEM private key"
  value       = local_sensitive_file.react_vm_private_key.filename
}

output "ssh_username" {
  description = "Default SSH username for Ubuntu"
  value       = "ubuntu"
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ${local_sensitive_file.react_vm_private_key.filename} ubuntu@${aws_eip.react_public_ip.public_ip}"
}