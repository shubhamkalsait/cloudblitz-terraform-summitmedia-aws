output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "ec2_instance_id" {
  description = "Instance ID of the EC2 edge host"
  value       = module.ec2.instance_id
}

output "ec2_public_ip" {
  description = "Public IP of the EC2 edge host (Elastic IP if create_eip=true)"
  value       = module.ec2.public_ip
}

output "security_group_ec2" {
  description = "ID of the EC2 security group"
  value       = module.security.ec2_sg_id
}
