variable "domain_name" {
  description = "Apex domain for the public hosted zone and ACM certificate. Use the name without a trailing dot."
  type        = string
  default     = "natours.app"
}
