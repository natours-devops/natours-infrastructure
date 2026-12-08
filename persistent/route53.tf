resource "aws_route53_zone" "public" {
  name = var.domain_name

  lifecycle {
    prevent_destroy = true
  }
}
