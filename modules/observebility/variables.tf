variable "cluster_name" {
  description = "Name of the EKS cluster to monitor"
  type        = string
}

variable "cloudwatch_role_arn" {
  description = "IAM role ARN for the CloudWatch Observability add-on's Pod Identity"
  type        = string
}

variable "alert_email" {
  description = "Email address to subscribe to the SNS alerts topic, or null"
  type        = string
  sensitive   = true
}

variable "dlq_name" {
  description = "SQS dead-letter queue name for the CloudWatch QueueName dimension"
  type        = string
}

variable "queue_name" {
  description = "Main SQS queue name for the CloudWatch QueueName dimension"
  type        = string
}
