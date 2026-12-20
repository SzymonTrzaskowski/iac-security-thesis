resource "aws_db_subnet_group" "main" {
  name       = "${var.project}-db-subnets"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

resource "aws_db_parameter_group" "postgres" {
  name   = "${var.project}-postgres16"
  family = "postgres16"

  # B16 (K4) - poprawione: baza wymaga polaczen szyfrowanych TLS
  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }
}

resource "aws_db_instance" "main" {
  identifier             = "${var.project}-db"
  engine                 = "postgres"
  engine_version         = "16"
  instance_class         = "db.t4g.micro"
  allocated_storage      = 20
  db_name                = "appdb"
  username               = var.db_username
  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name   = aws_db_parameter_group.postgres.name
  vpc_security_group_ids = [aws_security_group.db.id]

  # B21 (K6) - poprawione: haslo generowane i przechowywane przez AWS
  # w Secrets Manager, nie wystepuje w kodzie
  manage_master_user_password = true

  # B08 (K2) - poprawione: baza niedostepna z internetu
  publicly_accessible = false

  # B10 (K3) - poprawione: dane bazy szyfrowane kluczem KMS
  storage_encrypted = true
  kms_key_id        = aws_kms_key.main.arn

  # B29 (K8) - poprawione: ochrona przed usunieciem bazy
  deletion_protection = true

  # B30 (K8) - poprawione: automatyczne kopie zapasowe przechowywane 7 dni
  backup_retention_period = 7

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  skip_final_snapshot        = true
}

# B03 (K1) - poprawione: migawka bazy nie jest udostepniana innym kontom
resource "aws_db_snapshot" "pre_migration" {
  db_instance_identifier = aws_db_instance.main.identifier
  db_snapshot_identifier = "${var.project}-db-pre-migration"
}
