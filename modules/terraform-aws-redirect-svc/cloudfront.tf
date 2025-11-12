resource "aws_cloudfront_origin_access_control" "redirect_service" {
  name                              = local.name
  description                       = "OAC for ${local.origin_domain} redirect service"
  origin_access_control_origin_type = "lambda"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

resource "aws_cloudfront_distribution" "redirect_service" {
  enabled = true
  aliases = [local.origin_domain]

  origin {
    domain_name              = trimsuffix(trimprefix(module.lambda_function.lambda_function_url, "https://"), "/")
    origin_id                = local.origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.redirect_service.id

    custom_origin_config {
      origin_protocol_policy = "https-only"
      https_port             = 443
      http_port              = 80
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id       = local.origin_id
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    cache_policy_id = data.aws_cloudfront_cache_policy.caching_disabled.id
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.redirect_service.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}

resource "aws_acm_certificate" "redirect_service" {
  domain_name       = local.origin_domain
  validation_method = "DNS"
  tags              = var.tags
}
