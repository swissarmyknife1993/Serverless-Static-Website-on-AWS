variable "bucket_name" {
  description = "A unique name for the S3 bucket. Must be globally unique."
  type        = string
  default     = "nick-bucket101"
}

variable "aws_region" {
  description = "The AWS region to create resources in."
  type        = string
  default     = "us-east-1"
}