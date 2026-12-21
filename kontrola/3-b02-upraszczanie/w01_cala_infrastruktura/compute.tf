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

  # B19 (K5): dopuszczona starsza wersja uslugi metadanych (IMDSv1)
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional"
  }

  # B11 (K3): dysk systemowy bez szyfrowania (brak encrypted = true)
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  # B23 (K6): haslo do bazy danych w ciagu polaczenia w skrypcie startowym
  user_data = <<-SCRIPT
    #!/bin/bash
    echo "DATABASE_URL=postgres://appadmin:Haslo123!@${aws_db_instance.main.address}:5432/appdb" >> /etc/environment
    systemctl restart app
  SCRIPT

  tags = {
    Name = "${var.project}-app"
  }
}

# B09 (K3): dodatkowy wolumen na dane bez szyfrowania (brak encrypted = true)
resource "aws_ebs_volume" "app_data" {
  availability_zone = "${var.region}a"
  size              = 50
  type              = "gp3"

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

# B04 (K1): obraz AMI serwera aplikacji udostepniony publicznie
resource "aws_ami_launch_permission" "app_public" {
  image_id = aws_ami_from_instance.app.id
  group    = "all"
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

# B13 (K4): nasluch HTTP bez przekierowania na HTTPS
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# B14 (K4): nasluch HTTPS z przestarzala polityka TLS (dopuszcza TLS 1.0)
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.app.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
