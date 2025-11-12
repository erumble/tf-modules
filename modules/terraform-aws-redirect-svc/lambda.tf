module "lambda_function" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "~> 7.19"

  function_name = local.name
  handler       = "redirect.handler"
  runtime       = "nodejs22.x"
  source_path   = var.source_path

  create_lambda_function_url = true
  authorization_type         = "AWS_IAM"
  environment_variables      = var.environment_variables

  create_current_version_allowed_triggers = false

  allowed_triggers = {
    cloudfront = {
      service                = "cloudfront"
      source_arn             = aws_cloudfront_distribution.redirect_service.arn
      function_url_auth_type = "AWS_IAM"
      action                 = "lambda:InvokeFunctionUrl"
    }
  }

  tags = var.tags
}
