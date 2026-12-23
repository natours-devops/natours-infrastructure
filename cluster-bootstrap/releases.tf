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

data "terraform_remote_state" "infrastructure" {
  backend = "s3"
  config = {
    bucket = "natours-terraform-state"
    key    = "natours/infrastructure/terraform.tfstate"
    region = "us-east-1"
  }
}

locals {
  external_dns = data.terraform_remote_state.infrastructure.outputs.external_dns
}

resource "helm_release" "external_dns" {
  name       = "external-dns"
  namespace  = local.external_dns.namespace
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  version    = "1.24.0"

  atomic  = true
  wait    = true
  timeout = 600

  values = [yamlencode({
    provider         = { name = "aws" }
    sources          = ["ingress"]
    domainFilters    = [local.external_dns.domain_name]
    annotationFilter = "external-dns.kubernetes.io/alias=A"
    policy           = "upsert-only"
    registry         = "txt"
    txtOwnerId       = local.external_dns.txt_owner_id
    txtPrefix        = local.external_dns.txt_prefix
    serviceAccount   = { create = true, name = local.external_dns.service_account }
    extraArgs = {
      "aws-zone-type"        = "public"
      "zone-id-filter"       = local.external_dns.zone_id
      "ingress-class"        = "alb"
      "managed-record-types" = "A"
    }
  })]
}
