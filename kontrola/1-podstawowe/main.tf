# Pliki kontrolne: przeoczone bledy zapisane w najprostszej postaci.
# Kazdy zasob odpowiada jednemu przeoczeniu z punktu V.2.

provider "aws" {
  region = "eu-central-1"
}

# K02 - kontrola B02: polityka zasobnika z Principal "*" i akcja s3:GetObject
resource "aws_s3_bucket" "k02" {
  bucket = "kontrola-k02"
}

resource "aws_s3_bucket_policy" "k02" {
  bucket = aws_s3_bucket.k02.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "arn:aws:s3:::kontrola-k02/*"
    }]
  })
}

# K04 - kontrola B04: obraz AMI udostepniony publicznie
resource "aws_ami_launch_permission" "k04" {
  image_id = "ami-12345678"
  group    = "all"
}

# K11 - kontrola B11: dysk systemowy z jawnie wylaczonym szyfrowaniem
resource "aws_instance" "k11" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = false
  }
}

# K11b - kontrola B11: atrybut encrypted pominiety (jak w infrastrukturze testowej)
resource "aws_instance" "k11b" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 20
  }
}

# K15 - kontrola B15: polityka zasobnika bez wymuszenia aws:SecureTransport
resource "aws_s3_bucket" "k15" {
  bucket = "kontrola-k15"
}

resource "aws_s3_bucket_policy" "k15" {
  bucket = aws_s3_bucket.k15.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::123456789012:root" }
      Action    = "s3:GetObject"
      Resource  = "arn:aws:s3:::kontrola-k15/*"
    }]
  })
}

# K17 - kontrola B17: polityka roli z pelnymi uprawnieniami
resource "aws_iam_role_policy" "k17" {
  name = "kontrola-k17"
  role = "kontrola-rola"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "*"
      Resource = "*"
    }]
  })
}

# K23 - kontrola B23: haslo w ciagu polaczenia w skrypcie startowym
resource "aws_instance" "k23" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  user_data = <<-SCRIPT
    #!/bin/bash
    echo "DATABASE_URL=postgres://appadmin:Haslo123!@db.example.com:5432/appdb" >> /etc/environment
  SCRIPT
}
