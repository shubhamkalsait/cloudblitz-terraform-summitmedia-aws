variable "aws_region" {
  type        = string
  description = "AWS region for all resources"
  default     = "us-east-1"
}

variable "environment" {
  type        = string
  description = "Deployment environment label"
  default     = "dev"
}

variable "project_name" {
  type        = string
  description = "Short project name used in resource naming"
  default     = "summitmedia"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR for the VPC"
  default     = "10.42.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDRs for public subnets (one per AZ used)"
  default     = ["10.42.1.0/24", "10.42.2.0/24"]
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for the edge validator host"
  default     = "t3.small"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR allowed to SSH to EC2 (use /32 for your public IP)"
}

variable "create_eip" {
  type        = bool
  description = "Associate an Elastic IP with the EC2 instance"
  default     = true
}
