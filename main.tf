provider "aws" {
  region = "us-east-1"
}

# Creating a new VPC with a subnet
resource "aws_vpc" "my-app-vpc" {
  cidr_block = var.vpc_cidr_blocks
  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

module "myapp-subnet" {
  source = "./modules/subnet"
  subnet_cidr_blocks = var.subnet_cidr_blocks # referenced from the root module (variables.tf/terraform.tfvars)
  avail_zones = var.avail_zones
  env_prefix = var.env_prefix
  vpc_id = aws_vpc.my-app-vpc.id # referenced from the VPC resource created above
  # default_route_table_id = aws_vpc.my-app-vpc.default_route_table_id
}

module "myapp-server" {
  source = "./modules/webserver"
  vpc_id = aws_vpc.my-app-vpc.id
  subnet_id = module.myapp-subnet.subnet.id
  instance_type = var.instance_type
  public_key_path = var.public_key_path
  my_ip = var.my_ip
  avail_zones = var.avail_zones
  env_prefix = var.env_prefix
  image_name = var.image_name
}