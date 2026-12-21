# B12 (K3): brak automatycznej rotacji klucza (brak enable_key_rotation = true)
resource "aws_kms_key" "main" {
  description             = "Klucz do szyfrowania danych aplikacji"
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.project}-main"
  target_key_id = aws_kms_key.main.key_id
}
