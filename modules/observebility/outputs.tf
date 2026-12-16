output "alerts_topic_arn" {
  description = "ARN of the SNS topic for alarm notifications."
  value       = aws_sns_topic.alerts.arn
}

output "dashboard_url" {
  description = "CloudWatch console URL for the Natours dashboard."
  value       = "https://console.aws.amazon.com/cloudwatch/home?region=${local.dashboard_region}#dashboards:name=${urlencode(aws_cloudwatch_dashboard.natours.dashboard_name)}"
}
