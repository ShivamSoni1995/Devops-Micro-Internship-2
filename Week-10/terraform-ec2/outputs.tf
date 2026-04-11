output "instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.ec2.id
}

output "public_ip" {
  description = "Public IP address of the EC2 instance."
  value       = aws_instance.ec2.public_ip
}

output "public_dns" {
  description = "Public DNS name of the EC2 instance."
  value       = aws_instance.ec2.public_dns
}

output "security_group_id" {
  description = "Security group attached to the instance."
  value       = aws_security_group.ec2_sg.id
}