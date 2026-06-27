############################################
# S3 Bucket
############################################

resource "aws_s3_bucket" "website" {
  bucket = var.bucket_name

  tags = {
    Name        = "Terraform Static Website"
    Environment = "Dev"
    Project     = "Project-2"
  }
}

############################################
# Bucket Ownership Controls
############################################

resource "aws_s3_bucket_ownership_controls" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

############################################
# Public Access Block
############################################

resource "aws_s3_bucket_public_access_block" "website" {
  bucket = aws_s3_bucket.website.id

  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}

############################################
# Bucket ACL
############################################

resource "aws_s3_bucket_acl" "website" {
  depends_on = [
    aws_s3_bucket_ownership_controls.website,
    aws_s3_bucket_public_access_block.website
  ]

  bucket = aws_s3_bucket.website.id
  acl    = "public-read"
}

############################################
# Static Website Hosting
############################################

resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  index_document {
    suffix = "index.html"
  }
}

############################################
# Upload Website File
############################################

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.website.id
  key          = "index.html"
  source       = "website/index.html"
  content_type = "text/html"

  etag = filemd5("website/index.html")
}

############################################
# Bucket Policy (Public Read)
############################################

resource "aws_s3_bucket_policy" "website" {
  depends_on = [
    aws_s3_bucket_public_access_block.website
  ]

  bucket = aws_s3_bucket.website.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid = "PublicReadGetObject"

        Effect = "Allow"

        Principal = "*"

        Action = [
          "s3:GetObject"
        ]

        Resource = [
          "${aws_s3_bucket.website.arn}/*"
        ]
      }
    ]
  })
}