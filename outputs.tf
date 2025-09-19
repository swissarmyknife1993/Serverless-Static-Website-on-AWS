output "cloudfront_domain_name" {
  description = "The domain name for the CloudFront distribution."
  value       = aws_cloudfront_distribution.s3_distribution.domain_name
}