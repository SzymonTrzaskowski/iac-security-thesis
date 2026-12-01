resource "aws_instance" "bastion" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_a.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  monitoring                  = true
  ebs_optimized               = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "${var.project}-bastion"
  }
}

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = "t3.small"
  subnet_id              = aws_subnet.private_a.id
  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile   = aws_iam_instance_profile.app.name
  monitoring             = true
  ebs_optimized          = true

  # B19 (K5) - poprawione: wymagana wersja IMDSv2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # B11 (K3) - poprawione: dysk systemowy szyfrowany
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
    kms_key_id  = aws_kms_key.main.arn
  }

  # B23 (K6) - poprawione: skrypt przekazuje tylko adres bazy i identyfikator
  # sekretu; aplikacja pobiera haslo z Secrets Manager w trakcie dzialania
  user_data = <<-SCRIPT
    #!/bin/bash
    echo "DB_HOST=${aws_db_instance.main.address}" >> /etc/environment
    echo "DB_SECRET_ARN=${aws_secretsmanager_secret.db.arn}" >> /etc/environment
    systemctl restart app
  SCRIPT

  tags = {
    Name = "${var.project}-app"
  }
}

# B09 (K3) - poprawione: dodatkowy wolumen na dane szyfrowany
resource "aws_ebs_volume" "app_data" {
  availability_zone = "${var.region}a"
  size              = 50
  type              = "gp3"
  encrypted         = true
  kms_key_id        = aws_kms_key.main.arn

  tags = {
    Name = "${var.project}-app-data"
  }
}

resource "aws_volume_attachment" "app_data" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.app_data.id
  instance_id = aws_instance.app.id
}

resource "aws_ami_from_instance" "app" {
  name               = "${var.project}-app-image"
  source_instance_id = aws_instance.app.id
}

# B04 (K1) - poprawione: obraz AMI udostepniony tylko kontu kopii zapasowych
resource "aws_ami_launch_permission" "app_backup_account" {
  image_id   = aws_ami_from_instance.app.id
  account_id = var.backup_account_id
}

# --- Load balancer ---

resource "aws_lb" "app" {
  name                       = "${var.project}-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = [aws_subnet.public_a.id, aws_subnet.public_b.id]
  drop_invalid_header_fields = true

  access_logs {
    bucket  = aws_s3_bucket.logs.id
    prefix  = "alb"
    enabled = true
  }
}

resource "aws_lb_target_group" "app" {
  name     = "${var.project}-app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path = "/health"
  }
}

resource "aws_lb_target_group_attachment" "app" {
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = aws_instance.app.id
  port             = 80
}

# B13 (K4) - poprawione: nasluch HTTP przekierowuje na HTTPS
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# B14 (K4) - poprawione: polityka TLS dopuszczajaca tylko TLS 1.2 i 1.3
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.app.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
