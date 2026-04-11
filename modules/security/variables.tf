variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "Trusted CIDR for SSH (restrict to admin IP /32 in production)"
}
