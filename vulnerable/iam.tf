# --- Rola serwera aplikacji ---

resource "aws_iam_role" "app" {
  name = "${var.project}-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

# B17 (K5): pelne uprawnienia do wszystkich uslug i zasobow
resource "aws_iam_role_policy" "app_full_access" {
  name = "${var.project}-app-full-access"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}

# B18 (K5): wszystkie akcje S3 (s3:*) na zasobniku z kopiami zapasowymi
resource "aws_iam_role_policy" "app_backups" {
  name = "${var.project}-app-backups"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:*"
        Resource = [aws_s3_bucket.backups.arn, "${aws_s3_bucket.backups.arn}/*"]
      }
    ]
  })
}

resource "aws_iam_instance_profile" "app" {
  name = "${var.project}-app-profile"
  role = aws_iam_role.app.name
}

# --- Uzytkownik do wdrozen ---

resource "aws_iam_user" "deployer" {
  name = "${var.project}-deployer"
}

# B20 (K5): uzytkownik do wdrozen z pelnymi uprawnieniami administratora
resource "aws_iam_user_policy_attachment" "deployer_admin" {
  user       = aws_iam_user.deployer.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
