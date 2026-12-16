variable "cluster_name" {
  description = "EKS cluster name"
}

variable "sqs_queue_arn" {
  description = "Main SQS queue ARN for booking events"
}

variable "sqs_dlq_arn" {
  description = "Dead letter queue ARN"
}

variable "cluster_depends_on" {
  description = "Pass EKS cluster resource to create dependency"
  type        = any
  default     = null
}

variable "secret_arn" {
  description = "ARN of the Secrets Manager secret shared by the Natours services."
  type        = string
}

variable "external_dns" {
  description = "Hosted zone and record names that ExternalDNS is allowed to manage."
  type = object({
    zone_arn     = string
    record_names = list(string)
    txt_prefix   = string
  })
}
