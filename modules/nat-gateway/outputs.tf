
output "nat_gateway_id" {
  description = "ID cua NAT Gateway"
  value       = aws_nat_gateway.main.id
}

output "nat_eip" {
  description = "Dia chi Elastic IP cua NAT Gateway"
  value       = aws_eip.nat.public_ip
}
