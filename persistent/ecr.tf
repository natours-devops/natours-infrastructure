module "ecr" {
  source = "../modules/ecr"

  mutability = "IMMUTABLE"

  services = [
    "natours-frontend",
    "natours-api-gateway",
    "natours-auth-service",
    "natours-tour-service",
    "natours-review-service",
    "natours-booking-service",
    "natours-notification-service",
  ]

  image_count_to_keep = 10
}
