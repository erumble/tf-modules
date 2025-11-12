data "aws_route53_zone" "selected" {
  name = var.route53_zone_name
}

resource "aws_route53_record" "redirect_service_validation" {
  for_each = {
    for dvo in aws_acm_certificate.redirect_service.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }

  zone_id = data.aws_route53_zone.selected.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 300
  records = [each.value.record]
}

resource "aws_acm_certificate_validation" "redirect_service" {
  certificate_arn         = aws_acm_certificate.redirect_service.arn
  validation_record_fqdns = [for record in aws_route53_record.redirect_service_validation : record.fqdn]
}

resource "aws_route53_record" "redirect_service" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = var.subdomain
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.redirect_service.domain_name
    zone_id                = aws_cloudfront_distribution.redirect_service.hosted_zone_id
    evaluate_target_health = false
  }
}
