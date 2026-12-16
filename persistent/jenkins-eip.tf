resource "aws_eip" "jenkins" {
  domain = "vpc"

  lifecycle {
    prevent_destroy = true
  }
}
