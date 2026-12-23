output "hosted_zone_id" {
  description = "ID of the public Route 53 hosted zone."
  value       = aws_route53_zone.public.zone_id
}

output "hosted_zone_name" {
  description = "DNS name of the public Route 53 hosted zone."
  value       = aws_route53_zone.public.name
}

output "name_servers" {
  description = "The four Route 53 nameservers to configure at Name.com."
  value       = aws_route53_zone.public.name_servers
}

output "acm_certificate_arn" {
  description = "ARN of the validated ACM certificate for an ALB in us-east-1."
  value       = aws_acm_certificate_validation.public.certificate_arn
}

output "jenkins_eip_allocation_id" {
  description = "Allocation ID of the Elastic IP reserved for Jenkins."
  value       = aws_eip.jenkins.allocation_id
}

output "natours_secret_arn" {
  description = "ARN of the Natours application secret."
  value       = aws_secretsmanager_secret.natours.arn
}

output "ecr_repository_urls" {
  description = "Map of service name to ECR repository URL."
  value       = module.ecr.repository_urls
}

output "ecr_repository_arns" {
  description = "Map of service name to ECR repository ARN."
  value       = module.ecr.repository_arns
}
