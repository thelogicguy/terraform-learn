provider "aws" {
  region = "us-east-1"
}

# Variables

variable "cidr_blocks" {
  description = "cidr blocks & name tags for vpc and subnets"
  type = list(object({
    cidr_block = string
    name       = string
  }))
} 

# Creating a new VPC with a subnet
resource "aws_vpc" "development-vpc" {
  cidr_block = var.cidr_blocks[0].cidr_block
  tags = {
    Name = var.cidr_blocks[0].name
  }
}

resource "aws_subnet" "dev-subnet-1" {
    vpc_id = aws_vpc.development-vpc.id
    cidr_block = var.cidr_blocks[1].cidr_block
    availability_zone = "us-east-1a"
    tags = {
      Name = var.cidr_blocks[1].name
    }
}

# Using an existing VPC (default VPC in this case) to create a new subnet
data "aws_vpc" "existing-vpc" {
  default = true
}

resource "aws_subnet" "dev-subnet-2" {
    vpc_id = data.aws_vpc.existing-vpc.id
    cidr_block = var.cidr_blocks[2].cidr_block
    availability_zone = "us-east-1a"
    tags = {
      Name = var.cidr_blocks[2].name
    }
}

output "dev-vpc-id" {
  value = aws_vpc.development-vpc.id
}
output "dev-subnet-1-id" {
  value = aws_subnet.dev-subnet-1.id
}
output "dev-subnet-2-id" {
  value = aws_subnet.dev-subnet-2.id
}
