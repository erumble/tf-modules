locals {
  origin_domain = "${var.subdomain}.${var.route53_zone_name}"
  name          = replace("${local.origin_domain}-redirect-service", ".", "-")
  origin_id     = "${local.name}-lambda-origin"
}
