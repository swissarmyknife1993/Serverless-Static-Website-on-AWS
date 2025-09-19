terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}


# Define a map of file extensions to their MIME types
locals {
  mime_types = {
    ".html" = "text/html"
    ".css"  = "text/css"
    ".js"   = "application/javascript"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
  }
}




















################################################################################
# S3 Bucket for Website Content
################################################################################

resource "aws_s3_bucket" "website_bucket" {
  bucket = var.bucket_name

  # Tags are good practice for organization and billing
  tags = {
    Name        = "Static Website Bucket"
    Project     = "Portfolio Site"
    ManagedBy   = "Terraform"
  }
}

# Configure the bucket for static website hosting
resource "aws_s3_bucket_website_configuration" "website_config" {
  bucket = aws_s3_bucket.website_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}


# Upload all files from the 'src' directory to the S3 bucket
resource "aws_s3_object" "website_files" {
  for_each = fileset("${path.module}/src", "**")
  bucket   = aws_s3_bucket.website_bucket.id
  key      = each.value
  source   = "${path.module}/src/${each.value}"

  # Look up the content type from our map using the file extension
  # It defaults to "application/octet-stream" if the extension is not in the map
  content_type = lookup(local.mime_types, regex("\\.[^.]+$", each.value), "application/octet-stream")

  etag = filemd5("${path.module}/src/${each.value}")
}
################################################################################
# CloudFront Security & Bucket Policy
################################################################################

# Create a CloudFront Origin Access Identity (OAI)
# This creates a special CloudFront user that S3 can recognize.
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for ${var.bucket_name}"
}

# Create a bucket policy that ONLY allows access from the CloudFront OAI
data "aws_iam_policy_document" "s3_policy" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.website_bucket.arn}/*"] # Note the /* to apply to objects in the bucket

    principals {
      type        = "AWS"
      identifiers = [aws_cloudfront_origin_access_identity.oai.iam_arn]
    }
  }
}

# Attach the policy to the S3 bucket
resource "aws_s3_bucket_policy" "bucket_policy" {
  bucket = aws_s3_bucket.website_bucket.id
  policy = data.aws_iam_policy_document.s3_policy.json
}

################################################################################
# CloudFront Distribution
################################################################################

resource "aws_cloudfront_distribution" "s3_distribution" {
  origin {
    domain_name = aws_s3_bucket.website_bucket.bucket_regional_domain_name
    origin_id   = "S3-${var.bucket_name}"

    # Connect the OAI to the S3 origin
    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CDN for static website"
  default_root_object = "index.html"

  # Default cache behavior settings
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.bucket_name}"

    # This setting enforces HTTPS
    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  # Configure SSL/TLS settings
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  # Geographic restrictions
  restrictions {
    geo_restriction {
      restriction_type = "none" # You can change this to "whitelist" or "blacklist" if needed
    }
  }

  tags = {
    Name        = "Static Website CDN"
    Project     = "Portfolio Site"
    ManagedBy   = "Terraform"
  }
}