resource "aws_cloudwatch_log_group" "container_insights" {
  for_each = toset(["application", "performance"])

  name              = "/aws/containerinsights/${var.cluster_name}/${each.key}"
  retention_in_days = 7
}

resource "aws_eks_addon" "cloudwatch_observability" {
  cluster_name  = var.cluster_name
  addon_name    = "amazon-cloudwatch-observability"
  addon_version = "v8.0.1-eksbuild.1"

  pod_identity_association {
    service_account = "cloudwatch-agent"
    role_arn        = var.cloudwatch_role_arn
  }

  configuration_values = jsonencode({
    containerInsights = { enabled = true }
    containerLogs = {
      enabled = false
      fluentBit = {
        config = {
          # Keep workload stdout/stderr collection and skip host and data-plane logs.
          extraFiles = {
            "dataplane-log.conf" = "# Data-plane log collection disabled"
            "host-log.conf"      = "# Host log collection disabled"
          }
        }
      }
    }
    applicationSignals    = { enabled = false }
    otelContainerInsights = { enabled = false }
    otelPrometheusMonitor = { enabled = false }
    otlp                  = { enabled = false }
    manager = {
      applicationSignals = { autoMonitor = { monitorAllServices = false } }
    }
  })

  depends_on = [aws_cloudwatch_log_group.container_insights]
}
