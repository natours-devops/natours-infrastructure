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

variable "alert_email" {
  description = "Email address for SNS alerts. Leave unset to create only the topic."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.alert_email == null || can(regex("^[^\\s@]+@[^\\s@]+$", var.alert_email))
    error_message = "alert_email must be an email address without spaces."
  }
}
