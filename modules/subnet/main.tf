resource "aws_subnet" "my-app-subnet-1" {
    vpc_id = var.vpc_id
    cidr_block = var.subnet_cidr_blocks
    availability_zone = var.avail_zones
    tags = {
      Name = "${var.env_prefix}-subnet-1"
    }
}

# Internet Gateway and Route Table

resource "aws_internet_gateway" "my-app-igw" {
  vpc_id = var.vpc_id
  tags = {
    Name = "${var.env_prefix}-igw"
  }
}

resource "aws_route_table" "my-app-route-table" {
  vpc_id = var.vpc_id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my-app-igw.id
  }

  tags = {
    Name = "${var.env_prefix}-rtb"
  }
}

resource "aws_route_table_association" "a-rtb" {
  subnet_id      = aws_subnet.my-app-subnet-1.id
  route_table_id = aws_route_table.my-app-route-table.id
}

# Default Route Table (Optional)

/*resource "aws_default_route_table" "default" {
  default_route_table_id = aws_vpc.my-app-vpc.default_route_table_id

  route {
    cidr_block = "0.0.0.0"
    gateway_id = aws_internet_gateway.my-app-igw.id
  }
  tags = {
    Name = "${var.env_prefix}-main-rtb"
  }
}*/