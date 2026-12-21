# Druga kontrola B02 dla KICS: ktora roznica blokuje zapytanie

provider "aws" {
  region = "eu-central-1"
}

# K02b - jak w pliku kontrolnym, ale Resource odwoluje sie do atrybutu zasobnika
resource "aws_s3_bucket" "k02b" {
  bucket = "kontrola-k02b"
}

resource "aws_s3_bucket_policy" "k02b" {
  bucket = aws_s3_bucket.k02b.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.k02b.arn}/*"
    }]
  })
}

# K02c - jak w pliku kontrolnym, ale z identyfikatorem Sid (Resource zapisany wprost)
resource "aws_s3_bucket" "k02c" {
  bucket = "kontrola-k02c"
}

resource "aws_s3_bucket_policy" "k02c" {
  bucket = aws_s3_bucket.k02c.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicRead"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "arn:aws:s3:::kontrola-k02c/*"
    }]
  })
}
