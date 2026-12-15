output "cluster_role_arn" {
  value = aws_iam_role.cluster_role.arn
}

output "node_role_arn" {
  value = aws_iam_role.node_role.arn
}

output "cloudwatch_role_arn" {
  value = aws_iam_role.cloudwatch.arn

  depends_on = [aws_iam_role_policy_attachment.cloudwatch]
}

output "alb_controller_role_arn" {
  value = aws_iam_role.alb_controller.arn
}

output "booking_service_role_arn" {
  value = aws_iam_role.booking_service.arn
}

output "notification_service_role_arn" {
  value = aws_iam_role.notification_service.arn
}

output "backend_services_role_arn" {
  value = aws_iam_role.backend_services.arn
}

output "external_dns_role_arn" {
  description = "ARN of the ExternalDNS role after its Route 53 permissions are attached."
  value       = aws_iam_role.external_dns.arn

  depends_on = [aws_iam_policy.external_dns]
}
