
output "vpc_id" {
  description = "Created VPC ID"
  value       = aws_vpc.safeai_vpc.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.safeai_igw.id
}
output "security_group_id" {
  description = "SafeAI application security group ID"
  value       = aws_security_group.safeai_sg.id
}


output "ec2_instance_id" {
  value = aws_instance.safeai_server.id
}

output "ec2_public_ip" {
  value = aws_instance.safeai_server.public_ip
}

output "ec2_public_dns" {
  value = aws_instance.safeai_server.public_dns
}
