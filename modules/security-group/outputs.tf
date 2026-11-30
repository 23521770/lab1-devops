output "public_sg_id" {
  description = "ID of public EC2 security group"
  value       = aws_security_group.public.id
}

output "private_sg_id" {
  description = "ID of private EC2 security group"
  value       = aws_security_group.private.id
}