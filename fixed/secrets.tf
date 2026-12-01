resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project}/db-credentials"
  kms_key_id              = aws_kms_key.main.arn
  recovery_window_in_days = 7
}

# B24 (K6) - poprawione: haslo przekazywane jako zmienna wrazliwa,
# bez wartosci w kodzie (plik variables.tf)
resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id

  secret_string = jsonencode({
    username = var.db_username
    password = var.app_db_password
  })
}
