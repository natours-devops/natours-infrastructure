variable "name" {
  description = "Jenkins resource name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where Jenkins will run"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where Jenkins EC2 will run"
  type        = string
}

variable "tags" {
  description = "Tags for Jenkins resources"
  type        = map(string)
  default     = {}
}

variable "ecr_repository_arns" {
  description = "ECR repository ARNs Jenkins can access"
  type        = list(string)
}

variable "allowed_cidr" {
  description = "CIDR blocks allowed to access"
  type        =  string
}

variable "alb_security_group_id" {
  description = "ID of the ALB security group allowed to reach Jenkins on port 8080."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for Jenkins EC2"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "EC2 SSH key pair name"
  type        = string
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 15
}

variable "eip_allocation_id" {
  description = "Allocation ID of an existing Elastic IP to attach to Jenkins"
  type        = string
  default     = null
}
