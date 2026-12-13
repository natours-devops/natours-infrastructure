module "vpc" {
  source = "./modules/vpc"

  vpc_cidr = var.vpc_cidr
  vpc_name = "${var.project_name}_vpc"

  subnets = {
    "natours-public-us-east-1a" = {
      cidr_block        = "10.0.1.0/24"
      availability_zone = "${var.aws_region}a"
      public            = true
    }

    "natours-public-us-east-1b" = {
      cidr_block        = "10.0.2.0/24"
      availability_zone = "${var.aws_region}b"
      public            = true
    }

    "natours-private-us-east-1a" = {
      cidr_block        = "10.0.3.0/24"
      availability_zone = "${var.aws_region}a"
      public            = false
    }

    "natours-private-us-east-1b" = {
      cidr_block        = "10.0.4.0/24"
      availability_zone = "${var.aws_region}b"
      public            = false
    }
  }
  
  rt_public_name  = "${var.project_name}_public_rt"
  rt_private_name = "${var.project_name}_private_rt"
  igw_name = "${var.project_name}-igw"
  nat_name = "${var.project_name}-nat"
}

module "security_groups" {
  source = "./modules/security-groups"
  vpc_id = module.vpc.vpc_id
  
  security_group_names = {
    alb   = "${var.project_name}-alb-sg"
  }
}

module "iam" {
  source        = "./modules/iam"
  cluster_name  = var.project_name
  aws_region    = var.aws_region
  sqs_queue_arn = module.sqs.queue_arn
  sqs_dlq_arn   = module.sqs.dlq_arn

  external_dns = {
    zone_arn = data.aws_route53_zone.natours_public.arn
    record_names = concat(
      [local.external_dns.domain_name],
      [for subdomain in ["www", "api", "jenkins", "argocd"] : "${subdomain}.${local.external_dns.domain_name}"],
    )
    txt_prefix = local.external_dns.txt_prefix
  }
}

module "eks" {
  source           = "./modules/eks"
  cluster_name     = var.project_name
  vpc_id           = module.vpc.vpc_id
  private_subnets  = module.vpc.private_subnet_ids
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
}

data "terraform_remote_state" "persistent" {
  backend = "local"
  config  = { path = "${path.module}/persistent/terraform.tfstate" }
}

data "aws_route53_zone" "natours_public" {
  zone_id = data.terraform_remote_state.persistent.outputs.hosted_zone_id
}

locals {
  external_dns = {
    zone_id         = data.aws_route53_zone.natours_public.zone_id
    domain_name     = trimsuffix(data.aws_route53_zone.natours_public.name, ".")
    namespace       = "kube-system"
    service_account = "external-dns"
    txt_owner_id    = var.project_name
    txt_prefix      = "%%{record_type}-external-dns."
  }
}


module "ecr" {
  source = "./modules/ecr"

  mutability = "IMMUTABLE"

  services = [
    "natours-frontend-test",
    "natours-api-gateway-test",
    "natours-auth-service-test",
    "natours-tour-service-test",
    "natours-review-service-test",
    "natours-booking-service-test",
    "natours-notification-service-test"
  ]

  image_count_to_keep = 10
}

module "sqs" {
  source          = "./modules/sqs"
  queue_name      = var.project_name
}

module "pod-identity" {
  source = "./modules/pod-identity"

  cluster_name = module.eks.cluster_name

  associations = {
    external_dns = {
      namespace       = local.external_dns.namespace
      service_account = local.external_dns.service_account
      role_arn        = module.iam.external_dns_role_arn
    }
    alb_controller = {
      namespace       = "kube-system"
      service_account = "aws-load-balancer-controller"
      role_arn        = module.iam.alb_controller_role_arn
    }
    booking_service = {
      namespace       = "default"
      service_account = "booking-service-sa"
      role_arn        = module.iam.booking_service_role_arn
    }
    notification_service = {
      namespace       = "default"
      service_account = "notification-service-sa"
      role_arn        = module.iam.notification_service_role_arn
    }
    backend_services = {
      namespace       = "default"
      service_account = "natours-backend-sa"
      role_arn        = module.iam.backend_services_role_arn
    }
  }

  depends_on = [module.eks]
}

module "jenkins" {
  source = "./modules/jenkins"
  
  name = "${var.project_name}-jenkins"
  
  vpc_id = module.vpc.vpc_id
  subnet_id = module.vpc.public_subnet_ids["natours-public-us-east-1a"]
  ecr_repository_arns = values(module.ecr.repository_arns)
  allowed_cidr = var.my_ip_cidr
  alb_security_group_id = module.security_groups.alb_security_group_id
  
  ami_id        = var.jenkins_ami_id
  instance_type = var.jenkins_instance_type
  key_name = var.jenkins_key_name
  root_volume_size = 30
  eip_allocation_id = "eipalloc-053cb6d2800f5c65b"
  
  
  
  
  
  
  tags = {
    Project     = "natours"
    Environment = "production"
    Component   = "jenkins"
  }

}
