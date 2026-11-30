
# Module 1: VPC
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr = "10.0.0.0/16"
  vpc_name = "nt548-vpc"
}

# Module 2: Subnet
module "subnet" {
  source = "./modules/subnet"

  vpc_id              = module.vpc.vpc_id
  public_subnet_cidr  = "10.0.1.0/24"
  private_subnet_cidr = "10.0.2.0/24"

  availability_zone = "ap-southeast-1a"
}

# Module 3: Internet Gateway
module "internet_gateway" {
  source = "./modules/internet-gateway"

  vpc_id   = module.vpc.vpc_id
  igw_name = "nt548-internet-gateway"
}

# Module 4: NAT Gateway
module "nat_gateway" {
  source = "./modules/nat-gateway"

  public_subnet_id = module.subnet.public_subnet_id
  nat_name         = "nt548-nat-gateway"
}

# Module 5: Route table
module "route_table" {
  source = "./modules/route-table"

  vpc_id            = module.vpc.vpc_id
  public_subnet_id  = module.subnet.public_subnet_id
  private_subnet_id = module.subnet.private_subnet_id

  igw_id         = module.internet_gateway.igw_id
  nat_gateway_id = module.nat_gateway.nat_gateway_id

  name = "nt548"
}


## Module 6: Security-group
module "security_group" {
  source = "./modules/security-group"

  vpc_id = module.vpc.vpc_id
  name   = "nt548"
}

module "ec2" {
  source = "./modules/ec2"

  ami_id        = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  public_subnet_id  = module.subnet.public_subnet_id
  private_subnet_id = module.subnet.private_subnet_id

  public_sg_id  = module.security_group.public_sg_id
  private_sg_id = module.security_group.private_sg_id

  depends_on = [
    module.route_table
  ]
}