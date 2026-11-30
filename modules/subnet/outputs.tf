
output "public_subnet_id" {
  description = "ID cua Public Subnet"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID cua Private Subnet"
  value       = aws_subnet.private.id
}
