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