variable "aws_region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "project_name" {
  type    = string
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR notation"
  type        = string
}