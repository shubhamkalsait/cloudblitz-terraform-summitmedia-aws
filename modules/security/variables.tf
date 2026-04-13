variable "project_name" {
  type        = string
  description = "Short project name used in resource naming"
}

variable "environment" {
  type        = string
  description = "Deployment environment label (e.g. dev, staging, prod)"
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC to attach the security group to"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "Trusted CIDR for SSH (restrict to admin IP /32 in production)"
}
