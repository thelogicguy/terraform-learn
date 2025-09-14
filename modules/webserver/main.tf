
resource "aws_security_group" "my-app-sg" {
  vpc_id = var.vpc_id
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
    values = [var.image_name]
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
  subnet_id     = var.subnet_id
  vpc_security_group_ids = [aws_security_group.my-app-sg.id]
  availability_zone = var.avail_zones
  associate_public_ip_address = true
  key_name = aws_key_pair.ssh-key.key_name

  user_data = file("entry-script-data.sh")

  tags = {
    Name = "${var.env_prefix}-server"
  }
}
