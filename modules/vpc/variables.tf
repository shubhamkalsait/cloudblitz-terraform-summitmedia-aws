variable "project_name" {
  type        = string
  description = "Short project name used in resource naming"
}

variable "environment" {
  type        = string
  description = "Deployment environment label (e.g. dev, staging, prod)"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks for public subnets (one per AZ)"
}
