data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "edge" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.security_group_ids

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  metadata_options {
    http_tokens = "required"
  }

  user_data = <<-EOT
    #!/bin/bash
    set -euxo pipefail
    dnf update -y
    dnf install -y docker
    systemctl enable --now docker
    usermod -aG docker ec2-user
  EOT

  tags = {
    Name = "${var.project_name}-${var.environment}-edge-01"
    Role = "edge-validator"
  }
}

resource "aws_eip" "edge" {
  count    = var.create_eip ? 1 : 0
  domain   = "vpc"
  instance = aws_instance.edge.id

  tags = {
    Name = "${var.project_name}-${var.environment}-edge-eip"
  }
}
