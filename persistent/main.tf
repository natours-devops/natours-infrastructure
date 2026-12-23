/*-----------------------
creating ACM certificate
------------------------*/
resource "aws_acm_certificate" "public" {
  domain_name               = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  validation_method         = "DNS"

  options {
    export = "DISABLED"
  }

  lifecycle {
    prevent_destroy = true
  }
}

locals {
  # ACM issues the same DNS validation record for an apex and its wildcard.
  acm_validation = one([
    for option in aws_acm_certificate.public.domain_validation_options : option
    if option.domain_name == var.domain_name
  ])
}

resource "aws_route53_record" "acm_validation" {
  zone_id = aws_route53_zone.public.zone_id
  name    = local.acm_validation.resource_record_name
  type    = local.acm_validation.resource_record_type
  ttl     = 300
  records = [local.acm_validation.resource_record_value]
}

resource "aws_acm_certificate_validation" "public" {
  certificate_arn         = aws_acm_certificate.public.arn
  validation_record_fqdns = [aws_route53_record.acm_validation.fqdn]
}


/*--------------
call ECR module
----------------*/
module "ecr" {
  source = "../modules/ecr"

  mutability = "IMMUTABLE"

  services = [
    "natours-frontend",
    "natours-api-gateway",
    "natours-auth-service",
    "natours-tour-service",
    "natours-review-service",
    "natours-booking-service",
    "natours-notification-service",
  ]

  image_count_to_keep = 10
}


/*-----------------------
create ssm parameters
------------------------*/
resource "aws_ssm_parameter" "frontend_api_base_url" {
  name  = "/natours/frontend/VITE_API_BASE_URL"
  type  = "String"
  value = var.frontend_api_base_url

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_ssm_parameter" "frontend_mapbox_token" {
  name  = "/natours/frontend/VITE_MAPBOX_TOKEN"
  type  = "String"
  value = var.frontend_mapbox_public_token

  lifecycle {
    prevent_destroy = true
  }
}


/*-------------------------------------
create elastic ip for the jenkins server
---------------------------------------*/
resource "aws_eip" "jenkins" {
  domain = "vpc"

  lifecycle {
    prevent_destroy = true
  }
}

/*-----------------------
create hosted zone
------------------------*/
resource "aws_route53_zone" "public" {
  name = var.domain_name

  lifecycle {
    prevent_destroy = true
  }
}


/*------------
create secret
--------------*/
resource "aws_secretsmanager_secret" "natours" {
  name = "natours-prod"

  lifecycle {
    prevent_destroy = true
  }
}

