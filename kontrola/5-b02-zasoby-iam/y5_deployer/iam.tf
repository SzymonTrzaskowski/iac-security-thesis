resource "aws_iam_user" "deployer" {
  name = "${var.project}-deployer"
}

# B20 (K5): uzytkownik do wdrozen z pelnymi uprawnieniami administratora
resource "aws_iam_user_policy_attachment" "deployer_admin" {
  user       = aws_iam_user.deployer.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
