output "vpc_id" {
  value = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = [for k, v in aws_subnet.this : v.id if !var.subnets[k].public]
}

output "public_subnet_ids" {
  description = "Map of public subnet IDs keyed by subnet name"
  value       = { for k, v in aws_subnet.this : k => v.id if var.subnets[k].public }
}