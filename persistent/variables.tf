variable "domain_name" {
  description = "Apex domain for the public hosted zone and ACM certificate. Use the name without a trailing dot."
  type        = string
  default     = "natours.app"
}

variable "frontend_api_base_url" {
  description = "Public API base URL used by the Natours frontend."
  type        = string
}

variable "frontend_mapbox_public_token" {
  description = "Public Mapbox token used by the Natours frontend."
  type        = string

  validation {
    condition     = can(regex("^pk\\.[^\\s]+$", var.frontend_mapbox_public_token))
    error_message = "The frontend Mapbox token must be a public token beginning with pk."
  }
}
