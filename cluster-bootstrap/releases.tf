resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = "argocd"
  create_namespace = true
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.4"

  atomic  = true
  wait    = true
  timeout = 600

  values = [yamlencode({
    configs = {
      params = { "server.insecure" = "true" }
    }
    server = {
      service = { type = "ClusterIP" }
      ingress = { enabled = false }
    }
  })]
}

resource "helm_release" "aws_load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  namespace  = "kube-system"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.6.3"

  atomic  = true
  wait    = true
  timeout = 600

  values = [yamlencode({
    clusterName = var.eks_cluster_name
    region      = var.aws_region
    vpcId       = var.vpc_id
    # Match the Pod Identity association owned by the main Terraform root.
    serviceAccount = {
      create = true
      name   = "aws-load-balancer-controller"
    }
    controllerConfig = {
      featureGates = {
        ALBGatewayAPI      = false
        NLBGatewayAPI      = false
        GatewayListenerSet = false
      }
    }
  })]
}

resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  namespace  = "kube-system"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = "3.13.1"

  atomic  = true
  wait    = true
  timeout = 600
}
