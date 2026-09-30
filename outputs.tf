# output "private_subnet_ids" {
#   description = "Private subnet IDs passed to the root"
#   value       = module.vpc.private_subnet_ids
# }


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
output "jenkins_instance_id" {
  description = "Jenkins EC2 instance ID"
  value       = module.jenkins.instance_id
}

output "jenkins_private_ip" {
  description = "Jenkins EC2 private IP"
  value       = module.jenkins.private_ip
}

output "jenkins_public_ip" {
  description = "Jenkins EC2 public IP"
  value       = module.jenkins.public_ip
}

output "jenkins_security_group_id" {
  description = "Jenkins security group ID"
  value       = module.jenkins.security_group_id
}

output "jenkins_iam_role_arn" {
  description = "Jenkins IAM role ARN"
  value       = module.jenkins.iam_role_arn
}