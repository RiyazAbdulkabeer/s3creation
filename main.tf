# 1. Terraform & Provider Configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # Using the latest 2026 major version
    }
  }
}

provider "aws" {
  region = "us-east-1" 
}

# 2. Define a unique bucket name as a variable to make it easy to change
variable "bucket_name" {
  default = "my-public-read-bucket-2026-write-xyz" # CHANGE THIS to something unique!
}

# 3. The S3 Bucket Resource
resource "aws_s3_bucket" "public_bucket" {
  bucket = var.bucket_name

  tags = {
    Name        = "Public Read Bucket"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

# 4. CRITICAL: Unlock Public Access
# In 2026, AWS blocks all public access by default. We must turn these OFF.
resource "aws_s3_bucket_public_access_block" "public_access_unlock" {
  bucket = aws_s3_bucket.public_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 5. The Bucket Policy (Sets "Read" permission for everyone)
resource "aws_s3_bucket_policy" "allow_public_read" {
  bucket = aws_s3_bucket.public_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.public_bucket.arn}/*"
      }
    ]
  })

  # This ensures the "Unlock" happens before we try to set the policy
  depends_on = [aws_s3_bucket_public_access_block.public_access_unlock]
}

# 6. Output the URL so you can test it immediately
output "bucket_url" {
value = "https://${aws_s3_bucket.public_bucket.bucket}.s3.amazonaws.com"
}