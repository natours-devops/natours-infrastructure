resource "aws_secretsmanager_secret" "natours" {
  name = "natours-prod"

  lifecycle {
    prevent_destroy = true
  }
}
