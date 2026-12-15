variable "cluster_name" {
  description = "Name of the EKS cluster to monitor"
  type        = string
}

variable "cloudwatch_role_arn" {
  description = "IAM role ARN for the CloudWatch Observability add-on's Pod Identity"
  type        = string
}
