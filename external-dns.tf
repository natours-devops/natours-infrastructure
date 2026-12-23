data "terraform_remote_state" "persistent" {
  backend = "s3"
  config = {
    bucket = "natours-terraform-state"
    key    = "natours/persistent/terraform.tfstate"
    region = "us-east-1"
  }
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
