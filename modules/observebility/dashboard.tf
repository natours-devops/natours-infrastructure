locals {
  dashboard_region  = aws_cloudwatch_metric_alarm.eks_node_cpu.region
  node_cpu_query    = one(aws_cloudwatch_metric_alarm.eks_node_cpu.metric_query).expression
  node_memory_query = one(aws_cloudwatch_metric_alarm.eks_node_memory.metric_query).expression
  alb_5xx_query     = one(aws_cloudwatch_metric_alarm.alb_5xx.metric_query).expression

  dashboard_headings = [
    { title = "Alarm Overview", y = 0 },
    { title = "EKS Monitoring", y = 4 },
    { title = "Application Load Balancer Monitoring", y = 11 },
    { title = "SQS Monitoring", y = 24 },
  ]

  dashboard_insights = [
    {
      title      = "CPU utilization per worker node"
      x          = 0
      y          = 5
      expression = local.node_cpu_query
      axis       = { label = "Utilization (%)", min = 0, max = 100 }
      threshold  = aws_cloudwatch_metric_alarm.eks_node_cpu.threshold
    },
    {
      title      = "Memory utilization per worker node"
      x          = 12
      y          = 5
      expression = local.node_memory_query
      axis       = { label = "Utilization (%)", min = 0, max = 100 }
      threshold  = aws_cloudwatch_metric_alarm.eks_node_memory.threshold
    },
    {
      title      = "Total requests"
      x          = 0
      y          = 12
      expression = replace(local.alb_5xx_query, "HTTPCode_ELB_5XX_Count", "RequestCount")
      axis       = { label = "Requests per minute", min = 0 }
      threshold  = null
    },
    {
      title      = "Average target response time"
      x          = 12
      y          = 12
      expression = replace(local.alb_5xx_query, "SUM(HTTPCode_ELB_5XX_Count)", "AVG(TargetResponseTime)")
      axis       = { label = "Seconds", min = 0 }
      threshold  = null
    },
    {
      title      = "ALB-generated 5XX errors"
      x          = 0
      y          = 18
      expression = local.alb_5xx_query
      axis       = { label = "Errors per minute", min = 0 }
      threshold  = aws_cloudwatch_metric_alarm.alb_5xx.threshold
    },
    {
      title      = "Target-generated 5XX errors"
      x          = 12
      y          = 18
      expression = replace(local.alb_5xx_query, "HTTPCode_ELB_5XX_Count", "HTTPCode_Target_5XX_Count")
      axis       = { label = "Errors per minute", min = 0 }
      threshold  = null
    },
  ]

  dashboard_sqs = [
    { title = "Main queue visible messages", queue = var.queue_name, metric = "ApproximateNumberOfMessagesVisible" },
    { title = "Main queue messages in flight", queue = var.queue_name, metric = "ApproximateNumberOfMessagesNotVisible" },
    { title = "Dead-letter queue visible messages", queue = var.dlq_name, metric = "ApproximateNumberOfMessagesVisible" },
  ]

  dashboard_graph_defaults = {
    region = local.dashboard_region
    view   = "timeSeries"
    period = 60
    legend = { position = "bottom" }
  }
}

resource "aws_cloudwatch_dashboard" "natours" {
  dashboard_name = "${var.cluster_name}-dashboard"

  dashboard_body = jsonencode({
    start          = "-PT3H"
    periodOverride = "inherit"
    widgets = concat(
      [for heading in local.dashboard_headings : {
        type       = "text"
        x          = 0
        y          = heading.y
        width      = 24
        height     = 1
        properties = { markdown = "## ${heading.title}" }
      }],
      [{
        type   = "alarm"
        x      = 0
        y      = 1
        width  = 24
        height = 3
        properties = {
          alarms = [
            aws_cloudwatch_metric_alarm.eks_node_cpu.arn,
            aws_cloudwatch_metric_alarm.eks_node_memory.arn,
            aws_cloudwatch_metric_alarm.alb_5xx.arn,
            aws_cloudwatch_metric_alarm.dlq_messages_visible.arn,
          ]
          sortBy = "stateUpdatedTimestamp"
        }
      }],
      [for graph in local.dashboard_insights : {
        type   = "metric"
        x      = graph.x
        y      = graph.y
        width  = 12
        height = 6
        properties = merge(local.dashboard_graph_defaults, {
          title   = graph.title
          metrics = [[{ expression = graph.expression, id = "q1" }]]
          yAxis   = { left = merge(graph.axis, { showUnits = false }) }
          }, graph.threshold == null ? {} : {
          annotations = { horizontal = [{ label = "Alarm threshold", value = graph.threshold }] }
        })
      }],
      [for index, graph in local.dashboard_sqs : {
        type   = "metric"
        x      = index * 8
        y      = 25
        width  = 8
        height = 6
        properties = merge(local.dashboard_graph_defaults, {
          title   = graph.title
          metrics = [["AWS/SQS", graph.metric, "QueueName", graph.queue]]
          stat    = "Maximum"
          yAxis   = { left = { label = "Messages", min = 0, showUnits = false } }
        })
      }],
    )
  })
}
