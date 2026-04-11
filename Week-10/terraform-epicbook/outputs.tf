output "ec2_instance_id" {
  description = "EC2 instance ID for the EpicBook app server."
  value       = aws_instance.epicbook.id
}

output "ec2_public_ip" {
  description = "Elastic IP attached to the EpicBook EC2 instance."
  value       = aws_eip.ec2.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the EpicBook EC2 instance."
  value       = aws_instance.epicbook.public_dns
}

output "ssh_private_key_path" {
  description = "Local path to the generated EC2 PEM private key."
  value       = local_sensitive_file.ec2_private_key.filename
}

output "ssh_command" {
  description = "SSH command to connect to the EC2 instance."
  value       = "ssh -i ${local_sensitive_file.ec2_private_key.filename} ubuntu@${aws_eip.ec2.public_ip}"
}

output "rds_endpoint" {
  description = "RDS endpoint used by the EpicBook application."
  value       = aws_db_instance.epicbook.endpoint
}

output "rds_port" {
  description = "Port exposed by the EpicBook RDS MySQL instance."
  value       = aws_db_instance.epicbook.port
}

output "rds_database_name" {
  description = "Database name created on the RDS MySQL instance."
  value       = aws_db_instance.epicbook.db_name
}

output "rds_master_username" {
  description = "Master username configured for the RDS MySQL instance."
  value       = aws_db_instance.epicbook.username
}

output "vpc_id" {
  description = "VPC ID for the EpicBook infrastructure."
  value       = aws_vpc.epicbook.id
}

output "public_subnet_id" {
  description = "Public subnet ID used by the EC2 instance."
  value       = aws_subnet.public.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs used by the RDS subnet group."
  value       = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "ec2_security_group_id" {
  description = "Security group attached to the EC2 instance."
  value       = aws_security_group.ec2.id
}

output "rds_security_group_id" {
  description = "Security group attached to the RDS instance."
  value       = aws_security_group.rds.id
}