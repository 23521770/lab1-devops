
variable "vpc_id" {
  description = "ID cua VPC chua Subnet"
  type        = string
}

variable "public_subnet_cidr" {
  description = "Dia chi IP cua Public Subnet"
  type        = string
}

variable "private_subnet_cidr" {
  description = "Dia chi IP cua Private Subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone cua Subnet"
  type        = string
}
