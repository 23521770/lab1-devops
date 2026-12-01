variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "name" {
  description = "Prefix for security group names"
  type        = string
}

variable "allowed_ssh_cidr" {
  type = string
}