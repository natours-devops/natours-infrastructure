output "alb_security_group_id" {
  description = "ID of the Natours ALB security group."
  value       = aws_security_group.alb.id
}
