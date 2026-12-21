resource "aws_s3_bucket" "dane" {
  bucket = "iac-thesis-app-data"
}

resource "aws_s3_bucket_policy" "dane" {
  bucket = aws_s3_bucket.dane.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicRead"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.dane.arn}/*"
      }
    ]
  })
}
