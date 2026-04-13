output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.edge.id
}

output "public_ip" {
  description = "Public IP of the instance (Elastic IP if create_eip=true, otherwise auto-assigned)"
  value       = var.create_eip ? aws_eip.edge[0].public_ip : aws_instance.edge.public_ip
}
