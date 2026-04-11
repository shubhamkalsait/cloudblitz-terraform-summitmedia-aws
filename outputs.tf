output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "ec2_instance_id" {
  value = module.ec2.instance_id
}

output "ec2_public_ip" {
  value       = module.ec2.public_ip
  description = "Public IP (Elastic IP if create_eip=true)"
}

output "security_group_ec2" {
  value = module.security.ec2_sg_id
}
