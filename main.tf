provider "aws" {
  region = "us-east-1"
}

# Variables

variable "vpc_cidr_blocks" {}
variable "subnet_cidr_blocks" {}
variable "avail_zones" {}
variable "env_prefix" {}
variable "my_ip" {}
variable "instance_type" {}
variable "public_key_path" {}
variable "private_key_path" {}

# Creating a new VPC with a subnet

resource "aws_vpc" "my-app-vpc" {
  cidr_block = var.vpc_cidr_blocks
  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

resource "aws_subnet" "my-app-subnet-1" {
    vpc_id = aws_vpc.my-app-vpc.id
    cidr_block = var.subnet_cidr_blocks
    availability_zone = var.avail_zones
    tags = {
      Name = "${var.env_prefix}-subnet-1"
    }
}

# Internet Gateway and Route Table

resource "aws_internet_gateway" "my-app-igw" {
  vpc_id = aws_vpc.my-app-vpc.id
  tags = {
    Name = "${var.env_prefix}-igw"
  }
}

resource "aws_route_table" "my-app-route-table" {
  vpc_id = aws_vpc.my-app-vpc.id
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

resource "aws_security_group" "my-app-sg" {
  vpc_id = aws_vpc.my-app-vpc.id
  name   = "${var.env_prefix}-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = "${var.my_ip}"
    description = "SSH access from my IP"
  }

  ingress {
    from_port = 8080
    to_port = 8080
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP access from anywhere"
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    prefix_list_ids = []
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "${var.env_prefix}-sg"
  }
}

data "aws_ami" "latest-amazon-linux-image" {
  most_recent = true
  owners     = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023*-kernel-6.1-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  
}

resource "aws_key_pair" "ssh-key" {
  key_name   = "dev-key-pair"
  public_key = file(var.public_key_path)

  tags = {
    Name = "${var.env_prefix}-key"
  }
}

resource "aws_instance" "my-app-server" {
  ami           = data.aws_ami.latest-amazon-linux-image.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.my-app-subnet-1.id
  vpc_security_group_ids = [aws_security_group.my-app-sg.id]
  availability_zone = var.avail_zones
  associate_public_ip_address = true
  key_name = aws_key_pair.ssh-key.key_name

# user_data = file("entry-script-data.sh")

# Using terraform provisioners to run script after instance is created
  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file(var.private_key_path)
    host = self.public_ip

  provisioner "file" {
    source      = "entry-script-data.sh"
    destination = "/home/ec2-user/entry-script-data.sh"
  } 

  provisioner "remote-exec" {
    script = file("entry-script-data.sh")
  }

# if I want to run same file on a different instance.

  provisioner "file" {
    source      = "another-script.sh"
    destination = "/home/ec2-user/another-script.sh"

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file(var.private_key_path)
      host = another_server.public_ip
    }
  }

# local provisioner to run script on local machine after instance is created

  provisioner "local-exec" {
    command = "echo ${self.public_ip} >> instance_ips.txt"
  }

  tags = {
    Name = "${var.env_prefix}-server"
  }
}

output "aws_ami_id" {
  value       = data.aws_ami.latest-amazon-linux-image.id
}

output "instance_public_ip" {
  value = aws_instance.my-app-server.public_ip
} 
