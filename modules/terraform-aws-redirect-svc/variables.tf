variable "environment_variables" {
  description = "A map that defines environment variables for the Lambda Function."
  type        = map(string)
  default     = {}
}

variable "route53_zone_name" {
  description = "The name of the Route53 zone to create records in"
  type        = string
}

variable "source_path" {
  description = "Path to the source code to deploy"
  type        = string
}

variable "subdomain" {
  description = "The subdomain to create a redirect service for"
  type        = string
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
