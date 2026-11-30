output "vpc_id" {
  description = "ID của VPC được tạo"
  value       = aws_vpc.main.id
}