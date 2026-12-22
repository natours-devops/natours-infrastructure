resource "aws_cloudwatch_metric_alarm" "dlq_messages_visible" {
  alarm_name          = "${var.cluster_name}-dlq-messages-visible"
  alarm_description   = "The booking dead-letter queue has at least one visible message."
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    QueueName = var.dlq_name
  }
}

# The pinned AWS provider uses CloudFormation to manage this account setting.
resource "aws_cloudformation_stack" "cloudwatch_resource_tags" {
  name = "${var.cluster_name}-cloudwatch-resource-tags"

  template_body = jsonencode({
    Resources = {
      TelemetryEnrichment = {
        Type       = "AWS::ObservabilityAdmin::TelemetryEnrichment"
        Properties = { Scope = "ACCOUNT" }
      }
    }
  })
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "${var.cluster_name}-alb-5xx"
  alarm_description   = "The Natours Ingress ALB returned more than 10 load-balancer 5XX errors per minute in two periods."
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 10
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  metric_query {
    id          = "alb_errors"
    period      = 60
    return_data = true

    # The Natours Helm chart uses the cluster name as its IngressGroup name.
    expression = <<-SQL
      SELECT SUM(HTTPCode_ELB_5XX_Count)
      FROM SCHEMA("AWS/ApplicationELB", LoadBalancer)
      WHERE AWS.AccountId = CURRENT_ACCOUNT_ID()
        AND tag."elbv2.k8s.aws/cluster" = '${var.cluster_name}'
        AND tag."ingress.k8s.aws/stack" = '${var.cluster_name}'
      GROUP BY LoadBalancer
      ORDER BY MAX() DESC
    SQL
  }

  depends_on = [aws_cloudformation_stack.cloudwatch_resource_tags]
}

resource "aws_cloudwatch_metric_alarm" "eks_node_cpu" {
  alarm_name          = "${var.cluster_name}-eks-node-cpu"
  alarm_description   = "An EKS worker node exceeded 80 percent average CPU utilization in three one-minute periods."
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  metric_query {
    id          = "node_cpu"
    period      = 60
    return_data = true

    expression = <<-SQL
      SELECT AVG(node_cpu_utilization)
      FROM SCHEMA("ContainerInsights", ClusterName, InstanceId, NodeName)
      WHERE AWS.AccountId = CURRENT_ACCOUNT_ID()
        AND ClusterName = '${var.cluster_name}'
      GROUP BY NodeName, InstanceId
      ORDER BY MAX() DESC
    SQL
  }

  depends_on = [aws_eks_addon.cloudwatch_observability]
}

resource "aws_cloudwatch_metric_alarm" "eks_node_memory" {
  alarm_name          = "${var.cluster_name}-eks-node-memory"
  alarm_description   = "An EKS worker node exceeded 80 percent average memory utilization in three one-minute periods."
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  metric_query {
    id          = "node_memory"
    period      = 60
    return_data = true

    expression = <<-SQL
      SELECT AVG(node_memory_utilization)
      FROM SCHEMA("ContainerInsights", ClusterName, InstanceId, NodeName)
      WHERE AWS.AccountId = CURRENT_ACCOUNT_ID()
        AND ClusterName = '${var.cluster_name}'
      GROUP BY NodeName, InstanceId
      ORDER BY MAX() DESC
    SQL
  }

  depends_on = [aws_eks_addon.cloudwatch_observability]
}
