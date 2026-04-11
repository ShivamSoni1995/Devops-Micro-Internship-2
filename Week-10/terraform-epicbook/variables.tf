variable "aws_region" {
  description = "AWS region for the EpicBook infrastructure."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet used by EC2."
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_a_cidr" {
  description = "CIDR block for the first private subnet used by RDS."
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_subnet_b_cidr" {
  description = "CIDR block for the second private subnet used by RDS."
  type        = string
  default     = "10.0.3.0/24"
}

variable "ec2_instance_type" {
  description = "EC2 instance type for the EpicBook application server."
  type        = string
  default     = "t3.micro"
}

variable "db_instance_class" {
  description = "RDS instance class for the MySQL database."
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Database name created on the RDS MySQL instance."
  type        = string
  default     = "bookstore"
}

variable "db_username" {
  description = "Master username for the RDS MySQL instance."
  type        = string
  default     = "epicbookadmin"
}

variable "db_password" {
  description = "Master password for the RDS MySQL instance."
  type        = string
  sensitive   = true
}

variable "generated_key_name" {
  description = "Name of the AWS key pair Terraform will create for EC2 access."
  type        = string
  default     = "epicbook-ec2-key"
}

variable "private_key_filename" {
  description = "Local filename for the generated EC2 private key."
  type        = string
  default     = "epicbook-ec2-key.pem"
}

variable "ssh_allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the EC2 instance over SSH."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "http_allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the EC2 instance over HTTP."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "app_repo_url" {
  description = "EpicBook repository URL cloned onto the EC2 instance during bootstrap."
  type        = string
  default     = "https://github.com/pravinmishraaws/theepicbook"
}