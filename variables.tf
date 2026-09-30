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

variable "jenkins_ami_id" {
  description = "Ubuntu AMI ID for Jenkins"
  type        = string
}

variable "jenkins_key_name" {
  description = "EC2 key pair used for Jenkins"
  type        = string
}

variable "jenkins_instance_type" {
  description = "EC2 instance type used for Jenkins"
  type        = string
}