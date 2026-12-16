# output "private_subnet_ids" {
#   description = "Private subnet IDs passed to the root"
#   value       = module.vpc.private_subnet_ids
# }

output "eks_cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "HTTPS endpoint of the EKS Kubernetes API server."
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the EKS cluster."
  value       = module.eks.cluster_certificate_authority
}

output "vpc_id" {
  description = "ID of the VPC that hosts the EKS cluster."
  value       = module.vpc.vpc_id
}

output "aws_region" {
  description = "AWS region of the EKS cluster."
  value       = var.aws_region
}

output "alerts_topic_arn" {
  description = "ARN of the SNS topic for CloudWatch alarm notifications."
  value       = module.observebility.alerts_topic_arn
}

output "dashboard_url" {
  description = "CloudWatch console URL for the Natours dashboard."
  value       = module.observebility.dashboard_url
}

output "external_dns" {
  description = "ExternalDNS settings shared with the cluster bootstrap stack."
  value       = local.external_dns
}

output "external_dns_zone_id" {
  description = "ID of the existing public zone used by ExternalDNS."
  value       = local.external_dns.zone_id
}

output "ecr_repository_urls" {
  description = "All ECR repository URLs"
  value       = module.ecr.repository_urls
}


output "sqs_queue_url" {
  description = "Booking confirmed SQS queue URL"
  value       = module.sqs.queue_url
}

output "sqs_dlq_url" {
  description = "Dead letter queue URL"
  value       = module.sqs.dlq_url
}

#output of the jenkins
output "jenkins_private_ip" {
  description = "Jenkins EC2 private IP"
  value       = module.jenkins.private_ip
}

output "jenkins_public_ip" {
  description = "Jenkins EC2 public IP"
  value       = module.jenkins.public_ip
}
