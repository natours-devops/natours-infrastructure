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
