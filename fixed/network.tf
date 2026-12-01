resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project}-vpc"
  }
}

# B26 (K7) - poprawione: dzienniki przeplywu VPC zapisywane w zasobniku z logami
resource "aws_flow_log" "main" {
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  log_destination_type = "s3"
  log_destination      = "${aws_s3_bucket.logs.arn}/vpc-flow-logs/"
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "${var.region}a"
}

resource "aws_subnet" "public_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.region}b"
}

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "${var.region}a"
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "${var.region}b"
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# --- Load balancer: ruch HTTP/HTTPS z internetu (zamierzony) ---

resource "aws_security_group" "alb" {
  name        = "${var.project}-alb-sg"
  description = "Ruch HTTP i HTTPS z internetu do load balancera"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP z internetu"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS z internetu"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Ruch do serwerow aplikacji w VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }
}

# --- Bastion ---

resource "aws_security_group" "bastion" {
  name        = "${var.project}-bastion-sg"
  description = "Dostep administracyjny do serwera bastionu"
  vpc_id      = aws_vpc.main.id

  # B05 (K2) - poprawione: SSH tylko z sieci administratora
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "SSH do serwerow w VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

  # B06 (K2) - poprawione: panel administracyjny dostepny tylko przez bastion
  egress {
    description = "Panel administracyjny aplikacji"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }
}

# --- Serwery aplikacji (reguly w osobnych zasobach) ---

resource "aws_security_group" "app" {
  name        = "${var.project}-app-sg"
  description = "Serwery aplikacji"
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "app_http_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "HTTP z load balancera"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh_from_bastion" {
  security_group_id            = aws_security_group.app.id
  description                  = "SSH z bastionu"
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

# B06 (K2) - poprawione: panel administracyjny (port 8080) dostepny tylko z bastionu
resource "aws_vpc_security_group_ingress_rule" "app_admin_panel" {
  security_group_id            = aws_security_group.app.id
  description                  = "Panel administracyjny"
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_https_out" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS do aktualizacji i uslug AWS"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_db_out" {
  security_group_id = aws_security_group.app.id
  description       = "Polaczenia z baza danych"
  cidr_ipv4         = aws_vpc.main.cidr_block
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

# --- Baza danych ---

resource "aws_security_group" "db" {
  name        = "${var.project}-db-sg"
  description = "Baza danych PostgreSQL"
  vpc_id      = aws_vpc.main.id

  # B07 (K2) - poprawione: wartosc domyslna zmiennej db_allowed_cidr
  # ograniczona do sieci VPC (plik variables.tf)
  ingress {
    description = "PostgreSQL"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.db_allowed_cidr]
  }
}
