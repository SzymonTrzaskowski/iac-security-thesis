resource "aws_db_subnet_group" "main" {
  name       = "${var.project}-db-subnets"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

resource "aws_db_parameter_group" "postgres" {
  name   = "${var.project}-postgres16"
  family = "postgres16"

  # B16 (K4): baza przyjmuje polaczenia bez szyfrowania TLS
  parameter {
    name  = "rds.force_ssl"
    value = "0"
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

  # B21 (K6): haslo zapisane wprost w kodzie
  password = "Haslo123!"

  # B08 (K2): baza dostepna z internetu
  publicly_accessible = true

  # B10 (K3): brak storage_encrypted = true - dane bazy nie sa szyfrowane
  # B29 (K8): brak deletion_protection = true - baze mozna usunac jednym poleceniem

  # B30 (K8): automatyczne kopie zapasowe wylaczone
  backup_retention_period = 0

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  skip_final_snapshot        = true
}

# B03 (K1): migawka bazy udostepniona publicznie - kazde konto AWS
# moze ja skopiowac i odtworzyc z niej baze danych
resource "aws_db_snapshot" "pre_migration" {
  db_instance_identifier = aws_db_instance.main.identifier
  db_snapshot_identifier = "${var.project}-db-pre-migration"
  shared_accounts        = ["all"]
}
