output "public_ip" {
  description = "Jenkins public IP"
  value       = var.eip_allocation_id == null ? aws_instance.jenkins.public_ip : aws_eip_association.jenkins[0].public_ip
}
