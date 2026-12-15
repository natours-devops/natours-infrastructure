variable "eks_cluster_name" {
  description = "Name of the existing EKS cluster."
  type        = string
  nullable    = false
}

variable "eks_cluster_endpoint" {
  description = "HTTPS endpoint of the existing EKS Kubernetes API server."
  type        = string
  nullable    = false
}

variable "eks_cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data from the EKS stack."
  type        = string
  nullable    = false
}

variable "vpc_id" {
  description = "ID of the VPC that hosts the EKS cluster."
  type        = string
  nullable    = false
}

variable "aws_region" {
  description = "AWS region of the EKS cluster."
  type        = string
  nullable    = false
}
