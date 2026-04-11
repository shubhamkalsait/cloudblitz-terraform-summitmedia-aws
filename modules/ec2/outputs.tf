output "instance_id" {
  value = aws_instance.edge.id
}

output "public_ip" {
  value = var.create_eip ? aws_eip.edge[0].public_ip : aws_instance.edge.public_ip
}
