variable "project_name" {
  type        = string
  description = "Short project name used in resource naming"
}

variable "environment" {
  type        = string
  description = "Deployment environment label (e.g. dev, staging, prod)"
}

variable "subnet_id" {
  type        = string
  description = "ID of the subnet to launch the EC2 instance in"
}

variable "security_group_ids" {
  type        = list(string)
  description = "List of security group IDs to attach to the EC2 instance"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type (e.g. t3.small)"
}

variable "create_eip" {
  type        = bool
  description = "Whether to allocate and associate an Elastic IP with the instance"
}
