resource "aws_ssm_parameter" "frontend_api_base_url" {
  name  = "/natours/frontend/VITE_API_BASE_URL"
  type  = "String"
  value = var.frontend_api_base_url

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_ssm_parameter" "frontend_mapbox_token" {
  name  = "/natours/frontend/VITE_MAPBOX_TOKEN"
  type  = "String"
  value = var.frontend_mapbox_public_token

  lifecycle {
    prevent_destroy = true
  }
}
